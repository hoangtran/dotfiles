# .zprofile: read by login shells (SSH, a text console, tmux windows).
# zsh doesn't read ~/.profile by itself, and the SSH agent and other session settings are there.
[[ -r ~/.profile ]] && emulate sh -c '. ~/.profile'
