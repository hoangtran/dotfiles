# .zshrc: started from scratch, features added one at a time.
# bash still works, with its own .bashrc: type "bash" for it; "chsh -s /bin/bash" goes back for good.

# Environment, also when zsh isn't started from bash
typeset -U path                               # no duplicates in PATH
path+=(~/bin(N-/) ~/.local/bin(N-/) ~/.cargo/bin(N-/))
export EDITOR=vim PAGER=less BROWSER=firefox
export LESS=-R
# colours in man pages: bold blue, underline purple, search matches grey
export MANROFFOPT=-c                         # else newer groff sends its own codes and less ignores these
export LESS_TERMCAP_mb=$'\e[01;31m' LESS_TERMCAP_md=$'\e[01;38;5;74m' LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_so=$'\e[38;5;246m' LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_us=$'\e[04;38;5;146m' LESS_TERMCAP_ue=$'\e[0m'

# Habits from bash
setopt noclobber appendcreate                 # > won't overwrite a file, >| does; >> may create one
setopt ignoreeof                              # Ctrl+D doesn't close the shell
setopt autocd                                 # a folder's name alone goes there
setopt interactivecomments                    # allow # comments in pasted commands
setopt noflowcontrol                          # Ctrl+S doesn't freeze the terminal
[[ -t 0 ]] && stty -ixon
setopt nonomatch                              # a wildcard without matches is passed on as typed
setopt magicequalsubst                        # ~ works after =, as in --prefix=~/out
setopt numericglobsort                        # log2 before log10 in wildcards

# History, in its own file so bash's is left alone
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt histignoredups histignorespace incappendhistory
setopt extendedhistory                        # with times: "history -i" shows them
# not worth keeping: Up still finds them until the next command, but they aren't saved
zshaddhistory() { [[ ${1%%$'\n'} != (pwd|exit|clear|(fg|bg|history)*) ]] || return 2 }

# Vi mode, whatever EDITOR says; Esc takes effect after 0.1 s instead of 0.4 s
bindkey -v
KEYTIMEOUT=10

# Plugins: zinit (like vim-plug). It installs itself, then the plugins, on the first start.
# Update: "zinit self-update" and "zinit update --all"; "zinit list" shows what's loaded.
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -r $ZINIT_HOME/zinit.zsh ]]; then
  command mkdir -p "${ZINIT_HOME:h}"
  command git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
if [[ -r $ZINIT_HOME/zinit.zsh ]]; then
  source "$ZINIT_HOME/zinit.zsh"
  zinit light zsh-users/zsh-completions       # more completions; must be before compinit
fi

# Tab completion
autoload -Uz compinit && compinit
(( $+functions[zinit] )) && zinit cdreplay -q
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'   # upper or lower case both match

# Prompt: Starship (~/.config/starship.toml). Without it: (zsh) directory, then a red % after a failure
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%F{magenta}(zsh)%f %F{blue}%~%f %(?.%#.%F{red}%#%f) '
fi

# Claude Code: company account under ~/work, personal account elsewhere (same as .bashrc)
if [[ -d $HOME/.claude-personal ]]; then
  claude() {
    case "$PWD/" in
      "$HOME/work/"*) CLAUDE_CONFIG_DIR="$HOME/.claude" command claude "$@" ;;
      *)              CLAUDE_CONFIG_DIR="$HOME/.claude-personal" command claude "$@" ;;
    esac
  }
fi

# --- add new features below, one at a time ---

# zsh-vi-mode: more of Vim (ci", cs"', visual mode, vv edits the line in vim), cursor shape shows the mode.
# "sourcing": set its keys up now, not at the first prompt, or it would undo the fzf keys below
if (( $+functions[zinit] )); then
  ZVM_INIT_MODE=sourcing
  zinit light jeffreytse/zsh-vi-mode
fi

# fzf keys (apt package): Ctrl+R history, Ctrl+T files, Alt+C cd
[[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh

# Ctrl+T: list with fd, preview with bat. Ignored files are shown too (~/work's .gitignore hides
# every project repo), but not the build folders, which hold millions of files.
# (-x: on Ubuntu fd and bat are links to fdfind and batcat, dead until those are installed)
if [[ -x $commands[fd] ]]; then
  FZF_CTRL_T_COMMAND='fd --hidden --no-ignore'
  for _d in .git build tmp downloads sstate-cache build_dir staging_dir dl .venv node_modules; do
    FZF_CTRL_T_COMMAND+=" --exclude $_d"
  done
  unset _d
fi
if [[ -x $commands[bat] ]]; then
  FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then ls -F --color=always {}; else bat --style=numbers --color=always --line-range=:200 {}; fi'"
fi

# Ctrl+D on an empty line: a hint, instead of asking to list every command; else list the matches
ctrl-d-hint() { if [[ -z $BUFFER ]]; then zle -M "use 'exit' to leave the shell"; else zle list-choices; fi }
zle -N ctrl-d-hint
bindkey -M viins '^D' ctrl-d-hint
bindkey -M vicmd '^D' ctrl-d-hint

# Up/Down: only history lines that start with what's typed ("git" + Up); after zsh-vi-mode.
# While typing only: after Esc they step through all of history
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey -M viins '^[[A' up-line-or-beginning-search   '^[OA' up-line-or-beginning-search
bindkey -M viins '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search

# fzf-tab: choose Tab completions in fzf; after compinit, before the two plugins below
if (( $+functions[zinit] && $+commands[fzf] )); then
  zinit light Aloxaf/fzf-tab
  zstyle ':completion:*' menu no              # let fzf-tab show the matches, not zsh's menu
  zstyle ':fzf-tab:*' fzf-bindings 'ctrl-a:toggle'   # mark several; ctrl-space is tmux's prefix
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -F --color=always $realpath'
fi

# zoxide: "z part-of-name" jumps to a folder you've been in, "zi" chooses from a list in fzf
# (zinit also has a "zi" alias; zoxide takes it over, so type "zinit" in full)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# Aliases from .bashrc: only the ones in use, add more when missed
alias ls='ls -F --color=auto'
alias ll='ls -l'
alias la='ll -A'
alias grep='grep --color=auto'
alias df='df -h'
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'
alias sudo='sudo '                            # so aliases also work after sudo
alias back='cd -'
alias ..='cd ..'
alias g='git'
alias vi='vim'
# Pulsar GUI running on dev-pc, its window shown here (X forwarding)
alias pulsar-dev="ssh -Y -C dev-pc 'cd ~/work/pulsar_py && .venv/bin/python src/orion_functest_gui.py'"

# Xilinx Vivado 2025.2, where it's installed: tools on PATH, xsdb from the same version.
# Skipped when a Vivado is already set up, e.g. inherited from bash, so PATH doesn't grow
if [[ -f /opt/tools/Xilinx/2025.2/Vivado/settings64.sh ]]; then
  [[ -z $XILINX_VIVADO ]] && source /opt/tools/Xilinx/2025.2/Vivado/settings64.sh
  alias xsdb=/opt/tools/Xilinx/2025.2/Vivado/bin/xsdb
fi

# OSS CAD Suite: "cad" turns it on (with a short prompt mark), "deactivate" turns it off
if [[ -f /opt/oss-cad-suite/environment ]]; then
  cad() {
    source /opt/oss-cad-suite/environment
    PS1="%B%F{magenta}(cad)%f%b $_OLD_ENVIRONMENT_PS1"
  }
fi

# unpack archives, each into its own new folder: "extract sdk.zip" makes sdk/ here.
# A single compressed file (log.gz) is unpacked next to the original, which is kept.
extract() {
  local f name dir rc=0
  for f in "$@"; do
    [ -f "$f" ] && [ -r "$f" ] || { echo "extract: $f: not a readable file" >&2; rc=1; continue; }
    name=${f##*/}
    case $name in
      *.tar.*) ;;
      *.gz|*.Z) gzip -dkv -- "$f" || rc=1; continue ;;
      *.xz)     xz -dkv -- "$f" || rc=1; continue ;;
      *.bz2)    bzip2 -dkv -- "$f" || rc=1; continue ;;
      *.zst)    zstd -dk -- "$f" || rc=1; continue ;;
    esac
    dir=${name%.*}; dir=${dir%.tar}
    [ -n "$dir" ] && [ "$dir" != "$name" ] || dir=$name.extracted
    command mkdir -- "$dir" || { rc=1; continue; }
    if bsdtar -xf "$f" -C "./$dir"; then
      echo "$f -> $dir/"
    else
      echo "extract: $f: failed" >&2; rc=1
      command rmdir -- "$dir" 2>/dev/null   # only if nothing came out
    fi
  done
  return $rc
}

# --- keep these two last, syntax highlighting at the very end ---
if (( $+functions[zinit] )); then
  zinit light zsh-users/zsh-autosuggestions     # grey suggestion from history: right arrow accepts
  zinit light zsh-users/zsh-syntax-highlighting # command name green if it exists, red if not
fi
