# .zshrc: started from scratch, features added one at a time.
# bash stays the login shell and .bashrc is separate: type "zsh" to enter, "exit" to go back.

# History, in its own file so bash's is left alone
HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE INC_APPEND_HISTORY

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

# Prompt: (zsh) directory, then a red % after a failed command
PROMPT='%F{magenta}(zsh)%f %F{blue}%~%f %(?.%#.%F{red}%#%f) '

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

# fzf keys (apt package): Ctrl+R history, Ctrl+T files, Alt+C cd
[[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh

# fzf-tab: choose Tab completions in fzf; after compinit, before the two plugins below
if (( $+functions[zinit] && $+commands[fzf] )); then
  zinit light Aloxaf/fzf-tab
  zstyle ':completion:*' menu no              # let fzf-tab show the matches, not zsh's menu
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -F --color=always $realpath'
fi

# --- keep these two last, syntax highlighting at the very end ---
if (( $+functions[zinit] )); then
  zinit light zsh-users/zsh-autosuggestions     # grey suggestion from history: right arrow accepts
  zinit light zsh-users/zsh-syntax-highlighting # command name green if it exists, red if not
fi
