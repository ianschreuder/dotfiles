# ~/.bash_profile: bash login shells. Linked from the dotfiles repo by
# install.sh. zsh is the everyday shell; this keeps `bash -l` and anything
# that launches bash on the same PATH, aliases and functions.

# The following lines were added by Docker Desktop to add commands to your PATH.
export PATH="$PATH:/Users/ian/.docker/bin"
# End of Docker Desktop section.

# Set PATH, MANPATH, etc., for Homebrew: Apple Silicon first, then Intel.
if [ -x /opt/homebrew/bin/brew ]; then
	eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
	eval "$(/usr/local/bin/brew shellenv)"
fi

# Load the shared shell files. ~/.extra is for settings and secrets that stay
# out of the repo.
for file in ~/.{exports,aliases,functions,extra}; do
	# shellcheck source=/dev/null
	[ -r "$file" ] && [ -f "$file" ] && source "$file"
done
unset file

# Larger history, without consecutive duplicates
export HISTSIZE=32768
export HISTFILESIZE=$HISTSIZE
export HISTCONTROL=ignoredups

# Case-insensitive globbing (used in pathname expansion)
shopt -s nocaseglob

# Append to the Bash history file, rather than overwriting it
shopt -s histappend

# Autocorrect typos in path names when using `cd`
shopt -s cdspell

# Enable some Bash 4 features when possible:
# * `autocd`, e.g. `**/qux` will enter `./foo/bar/baz/qux`
# * Recursive globbing, e.g. `echo **/*.txt`
for option in autocd globstar; do
	shopt -s "$option" 2> /dev/null
done
unset option

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
[ -e "$HOME/.ssh/config" ] && complete -o "default" -o "nospace" -W "$(grep "^Host" ~/.ssh/config | grep -v "[?*]" | cut -d " " -f2 | tr ' ' '\n')" scp sftp ssh
