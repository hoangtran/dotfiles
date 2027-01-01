# ~/.zshrc
#
# To go back to bash: type "bash", or "chsh -s /bin/bash" for good.
# The order of the sections matters where a comment says so.


##############################################################################
# ENVIRONMENT
##############################################################################

# no duplicates in PATH
typeset -U path
path+=(~/bin(N-/) ~/.local/bin(N-/) ~/.cargo/bin(N-/))
# macOS: own programs before Homebrew's
[[ $OSTYPE == darwin* ]] && path=(~/bin(N-/) ~/.local/bin(N-/) /usr/local/bin(N-/) $path)

export EDITOR=vim
export PAGER=less
(( $+commands[firefox] )) && export BROWSER=firefox
export LESS=-R

# Colours in man pages: bold blue, underline purple, search matches grey.
# Without MANROFFOPT, newer groff sends its own codes and less ignores these.
export MANROFFOPT=-c
export LESS_TERMCAP_mb=$'\e[01;31m'
export LESS_TERMCAP_md=$'\e[01;38;5;74m'
export LESS_TERMCAP_me=$'\e[0m'
export LESS_TERMCAP_so=$'\e[38;5;246m'
export LESS_TERMCAP_se=$'\e[0m'
export LESS_TERMCAP_us=$'\e[04;38;5;146m'
export LESS_TERMCAP_ue=$'\e[0m'


##############################################################################
# OPTIONS
##############################################################################

setopt autocd                 # a folder's name alone goes there
setopt ignoreeof              # Ctrl+D doesn't close the shell
setopt interactivecomments    # allow # comments in pasted commands

setopt noclobber              # > won't overwrite a file, >| does
setopt appendcreate           # >> may create a file

setopt nonomatch              # a wildcard without matches is passed on as typed
setopt numericglobsort        # log2 before log10 in wildcards
setopt magicequalsubst        # ~ works after =, as in --prefix=~/out

# Ctrl+S doesn't freeze the terminal
setopt noflowcontrol
[[ -t 0 ]] && stty -ixon


##############################################################################
# HISTORY
##############################################################################

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

setopt incappendhistory       # save each command right away
setopt extendedhistory        # with times: "history -i" shows them
setopt histignoredups         # not the same command twice in a row
setopt histignorespace        # not commands that start with a space

# Don't save these either
zshaddhistory() {
  [[ ${1%%$'\n'} != (pwd|exit|clear|(fg|bg|history)*) ]] || return 2
}


##############################################################################
# PLUGIN MANAGER: zinit (like vim-plug)
##############################################################################

# Installs itself and the plugins on the first start.
#   zinit update --all     update the plugins
#   zinit self-update      update zinit
#   zinit list             show what's loaded

ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"

if [[ ! -r $ZINIT_HOME/zinit.zsh ]]; then
  command mkdir -p "${ZINIT_HOME:h}"
  command git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

[[ -r $ZINIT_HOME/zinit.zsh ]] && source "$ZINIT_HOME/zinit.zsh"


##############################################################################
# PROMPT: Starship (~/.config/starship.toml)
##############################################################################

if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%F{magenta}(zsh)%f %F{blue}%~%f %(?.%#.%F{red}%#%f) '
fi


##############################################################################
# DONE MESSAGE: a desktop message when a long command ends (~/bin/tmux-done)
##############################################################################

# Invisible marks tell tmux where a command starts (C) and ends (D, exit code).
# Also over ssh, where TERM is still tmux's: the tmux on your side then sees them.
if [[ $TERM == tmux* ]]; then
  zmodload zsh/datetime
  autoload -Uz add-zsh-hook

  _done_start() {
    _done_cmd=$1 _done_t0=$EPOCHSECONDS
    print -n '\e]133;C\a'
  }
  _done_end() {
    local code=$?
    [[ -n $_done_t0 ]] || return   # Enter on an empty line
    # tmux doesn't know the command's text, so leave it there, for long ones only
    if [[ -n $TMUX_PANE ]] && (( EPOCHSECONDS - _done_t0 >= 9 )); then
      command tmux set-option -p -t $TMUX_PANE -- @cmd "${${${_done_cmd# }%%$'\n'*}[1,80]}" 2>/dev/null
    fi
    unset _done_t0 _done_cmd
    print -n "\e]133;D;$code\a"
  }
  add-zsh-hook preexec _done_start
  add-zsh-hook precmd _done_end
fi


##############################################################################
# VI MODE
##############################################################################

# Vi keys whatever EDITOR says; Esc takes effect after 0.1 s
bindkey -v
KEYTIMEOUT=10

# zsh-vi-mode: more of Vim (ci", cs"', visual mode, vv edits the line in vim),
# and the cursor's shape shows the mode.
# Must come before the fzf keys and KEY BINDINGS, or it undoes them;
# "sourcing" makes it set its keys now, not at the first prompt.
if (( $+functions[zinit] )); then
  ZVM_INIT_MODE=sourcing
  zinit light jeffreytse/zsh-vi-mode
fi


##############################################################################
# COMPLETION
##############################################################################

# More completions; must come before compinit
(( $+functions[zinit] )) && zinit light zsh-users/zsh-completions

# Docker Desktop's (macOS)
[[ -d ~/.docker/completions ]] && fpath=(~/.docker/completions $fpath)

autoload -Uz compinit && compinit
(( $+functions[zinit] )) && zinit cdreplay -q

# Upper or lower case both match
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

# Files and folders in the lists get the colours ls gives them
[[ -z $LS_COLORS ]] && (( $+commands[dircolors] )) && eval "$(dircolors -b)"
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# fzf-tab: choose completions in fzf; must come after compinit.
# Ctrl+A marks several (Ctrl+Space is tmux's prefix).
if (( $+functions[zinit] && $+commands[fzf] )); then
  zinit light Aloxaf/fzf-tab
  zstyle ':completion:*' menu no
  zstyle ':fzf-tab:*' fzf-bindings 'ctrl-a:toggle'
  zstyle ':fzf-tab:complete:(cd|z|__zoxide_z):*' fzf-preview 'ls -F --color=always $realpath'
fi


##############################################################################
# TOOLS
##############################################################################

# --- fzf: Ctrl+R history, Ctrl+T files, Alt+C cd ---

# Its scripts are in a different folder on Ubuntu, Arch and macOS (Homebrew)
for _fzf_dir in /usr/share/doc/fzf/examples /usr/share/fzf /opt/homebrew/opt/fzf/shell; do
  [[ -r $_fzf_dir/key-bindings.zsh ]] && break
done
[[ -r $_fzf_dir/key-bindings.zsh ]] && source $_fzf_dir/key-bindings.zsh

# Ctrl+T lists with fd. Ignored files are shown too (~/work's .gitignore hides every
# project repo), but not the build folders, which hold millions of files.
# (-x: on Ubuntu fd and bat are links to fdfind and batcat, dead until those are installed)
if [[ -x $commands[fd] ]]; then
  FZF_CTRL_T_COMMAND='fd --hidden --no-ignore'
  for _d in .git build tmp downloads sstate-cache build_dir staging_dir dl .venv node_modules; do
    FZF_CTRL_T_COMMAND+=" --exclude $_d"
  done
  unset _d
fi

# ... and previews with bat
if [[ -x $commands[bat] ]]; then
  FZF_CTRL_T_OPTS="--preview 'if [ -d {} ]; then ls -F --color=always {}; else bat --style=numbers --color=always --line-range=:200 {}; fi'"
fi

# "vim docs/**" + Tab: search everything under docs/ ("cd **" and "z **": folders only).
# Also "ssh **" hosts, "kill **" processes, "export **" variables. Tab without ** is still
# fzf-tab, so this must come after it. Lists with fd, the same files as Ctrl+T.
if [[ -r $_fzf_dir/completion.zsh ]]; then
  FZF_COMPLETION_DIR_COMMANDS='cd pushd rmdir z'
  if [[ -x $commands[fd] ]]; then
    _fzf_compgen_path() { ${=FZF_CTRL_T_COMMAND} . "$1" | sed 's@^\./@@' }
    _fzf_compgen_dir()  { ${=FZF_CTRL_T_COMMAND} --type d . "$1" | sed 's@^\./@@' }
  fi
  source $_fzf_dir/completion.zsh
fi
unset _fzf_dir


# --- zoxide: "z part-of-name" jumps to a folder you've been in, "zi" chooses from a list ---

# It takes over zinit's "zi" alias, so type "zinit" in full
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"


# --- Xilinx Vivado 2025.2 ---

# Skipped when a Vivado is already set up, e.g. inherited from bash
if [[ -f /opt/tools/Xilinx/2025.2/Vivado/settings64.sh ]]; then
  [[ -z $XILINX_VIVADO ]] && source /opt/tools/Xilinx/2025.2/Vivado/settings64.sh
  alias xsdb=/opt/tools/Xilinx/2025.2/Vivado/bin/xsdb
fi


# --- OSS CAD Suite: "cad" turns it on, "deactivate" turns it off ---

if [[ -f /opt/oss-cad-suite/environment ]]; then
  cad() {
    source /opt/oss-cad-suite/environment
    PS1="%B%F{magenta}(cad)%f%b $_OLD_ENVIRONMENT_PS1"
  }
fi


# --- Claude Code: company account under ~/work, personal account elsewhere ---

if [[ -d $HOME/.claude-personal ]]; then
  claude() {
    case "$PWD/" in
      "$HOME/work/"*) CLAUDE_CONFIG_DIR="$HOME/.claude" command claude "$@" ;;
      *)              CLAUDE_CONFIG_DIR="$HOME/.claude-personal" command claude "$@" ;;
    esac
  }
fi


##############################################################################
# KEY BINDINGS
##############################################################################

# Up/Down: only history lines that start with what's typed ("git" + Up).
# While typing only: after Esc they step through all of history.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey -M viins '^[[A' up-line-or-beginning-search
bindkey -M viins '^[OA' up-line-or-beginning-search
bindkey -M viins '^[[B' down-line-or-beginning-search
bindkey -M viins '^[OB' down-line-or-beginning-search

# Ctrl+D: a hint on an empty line, else list the matches
ctrl-d-hint() {
  if [[ -z $BUFFER ]]; then
    zle -M "use 'exit' to leave the shell"
  else
    zle list-choices
  fi
}
zle -N ctrl-d-hint

bindkey -M viins '^D' ctrl-d-hint
bindkey -M vicmd '^D' ctrl-d-hint


##############################################################################
# FUNCTIONS
##############################################################################

# extract sdk.zip: unpacks into a new folder sdk/ here; several archives at once work too.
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

# y: yazi, the file manager; quitting with q leaves you in the folder you were looking at,
# with Q in the one you started from.
y() {
  local tmp dir
  tmp=$(mktemp -t yazi-cwd.XXXXXX) || return
  command yazi "$@" --cwd-file="$tmp"
  dir=$(<"$tmp")
  command rm -f -- "$tmp"
  [[ -n $dir && $dir != "$PWD" && -d $dir ]] && builtin cd -- "$dir"
  return 0
}


##############################################################################
# ALIASES
##############################################################################

# Listing
alias ls='ls -F --color=auto'
alias ll='ls -l'
alias la='ll -A'

# Ask before overwriting or deleting
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'

# Moving around
alias ..='cd ..'
alias back='cd -'

# Short names and defaults
alias g='git'
alias lg='lazygit'
alias vi='vim'
alias df='df -h'
alias grep='grep --color=auto'

# The space makes aliases work after sudo too
alias sudo='sudo '

# Pulsar GUI running on dev-pc, its window shown here (X forwarding)
alias pulsar-dev="ssh -Y -C dev-pc 'cd ~/work/pulsar_py && .venv/bin/python src/orion_functest_gui.py'"


##############################################################################
# LAST PLUGINS: keep these at the very end, syntax highlighting last
##############################################################################

if (( $+functions[zinit] )); then
  # Grey suggestion from history: right arrow accepts
  zinit light zsh-users/zsh-autosuggestions

  # Command name green if it exists, red if not
  zinit light zsh-users/zsh-syntax-highlighting
fi
