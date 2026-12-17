# ~/.zshrc: interactive zsh. Linked from the dotfiles repo by install.sh.
# Settings for one machine only, and every secret, go in ~/.extra (not in the
# repo), which is loaded last.

# Environment and PATH, shared with bash
[ -r ~/.exports ] && source ~/.exports

# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
export ZSH_DISABLE_COMPFIX=true
ZSH_THEME="robbyrussell"
# The docker plugin generates tab completion from `docker completion zsh`,
# which covers `docker compose` and the other CLI plugins.
plugins=(git docker)
[ -r "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# Aliases and functions load after oh-my-zsh so they win over plugin aliases.
for file in ~/.aliases ~/.functions ~/.extra; do
  [ -r "$file" ] && source "$file"
done
unset file

## Run `claude` through the profile wrapper so it picks up whichever account
## environment is active *now* (a static CLAUDE_CONFIG_DIR would freeze at shell
## start and ignore a later `switch-claude`). See ~/sync-claude/README.md.
claude() {
  local wrapper=~/sync-claude/claude-profile-wrapper bin
  bin="$(whence -p claude)" || { print -u2 "claude: no binary on PATH"; return 127 }
  if [[ -x "$wrapper" ]]; then
    "$wrapper" "$bin" "$@"
  else
    "$bin" "$@"
  fi
}
