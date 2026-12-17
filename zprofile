# ~/.zprofile: zsh login shells. Linked from the dotfiles repo by install.sh.

# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/ian/.docker/bin"
# End of Docker Desktop section.

# Set PATH, MANPATH, etc., for Homebrew: Apple Silicon first, then Intel.
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi
