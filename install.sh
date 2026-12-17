#!/usr/bin/env bash
#
# Set up a Mac from this repo: link the dotfiles into $HOME, then install
# Homebrew and the Brewfile, oh-my-zsh and Claude Code.
#
# Safe to run again. A finished step is skipped, and a file that a link would
# replace is moved to ~/.dotfiles-backup first, never deleted.
#
# Written for the bash 3.2 that ships with macOS: no associative arrays,
# no mapfile, no ${var,,}.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Files linked into $HOME: <name> becomes ~/.<name>.
# To add a dotfile, create it in this directory, add its name here and run
# ./install.sh --links
LINKS=(
	zshrc
	zprofile
	bash_profile
	bashrc
	exports
	aliases
	functions
	gitconfig
	gitattributes
	gitignore_global
	vimrc
)

# Directories the dotfiles expect to exist (vimrc keeps its state here).
DIRS=(
	"$HOME/.vim/backups"
	"$HOME/.vim/swaps"
	"$HOME/.vim/undo"
)

BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
ASSUME_YES=0
LINKS_ONLY=0
REPLACE_ALL=0
SKIPPED=0
WARNINGS=0
FAILED=0

usage() {
	cat <<'EOF'
Usage: ./install.sh [options]

  -n, --dry-run   show what would change, change nothing
  -y, --yes       answer yes to every question
  -l, --links     only link the dotfiles: skip Homebrew, the Brewfile,
                  oh-my-zsh, Claude Code and the login shell
  -h, --help      show this help

With no options it links the dotfiles, then offers each install step in turn.
EOF
}

say()  { printf '%s\n' "$*"; }
step() { printf '\n==> %s\n' "$*"; }

warn() {
	printf '  warning   %s\n' "$*" >&2
	WARNINGS=$((WARNINGS + 1))
}

fail() {
	printf '  failed    %s\n' "$*" >&2
	FAILED=$((FAILED + 1))
}

# Show a path under $HOME as ~/...
tilde() {
	# shellcheck disable=SC2088  # the ~ is text for the screen, not a path to expand
	case "$1" in
		"$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;;
		*) printf '%s' "$1" ;;
	esac
}

# Ask a yes/no question. A dry run assumes yes so it shows every step.
confirm() {
	if [ "$ASSUME_YES" -eq 1 ] || [ "$DRY_RUN" -eq 1 ]; then
		return 0
	fi
	if [ ! -t 0 ]; then
		say "  skipped   $1 (no terminal to ask on; pass --yes)"
		return 1
	fi
	local reply=""
	read -r -p "  $1 [y/N] " reply || true
	case "$reply" in
		y|Y|yes|YES) return 0 ;;
		*) return 1 ;;
	esac
}

# Ask before replacing something that already exists in $HOME.
should_replace() {
	if [ "$ASSUME_YES" -eq 1 ] || [ "$REPLACE_ALL" -eq 1 ] || [ "$DRY_RUN" -eq 1 ]; then
		return 0
	fi
	if [ ! -t 0 ]; then
		return 1
	fi
	local reply=""
	while true; do
		read -r -p "  replace $(tilde "$1")? (the current one moves to $(tilde "$BACKUP_DIR")) [y]es [n]o [a]ll [q]uit " reply || return 1
		case "$reply" in
			y|Y) return 0 ;;
			a|A) REPLACE_ALL=1; return 0 ;;
			n|N|'') return 1 ;;
			q|Q) say "stopped"; exit 1 ;;
		esac
	done
}

backup() {
	if [ "$DRY_RUN" -eq 1 ]; then
		say "  would move $(tilde "$1") to $(tilde "$BACKUP_DIR")/"
		return 0
	fi
	mkdir -p "$BACKUP_DIR"
	mv "$1" "$BACKUP_DIR/"
	say "  moved     $(tilde "$1") to $(tilde "$BACKUP_DIR")/"
}

make_dirs() {
	local dir
	for dir in "${DIRS[@]}"; do
		if [ -d "$dir" ]; then
			say "  ok        $(tilde "$dir")"
		elif [ "$DRY_RUN" -eq 1 ]; then
			say "  would create $(tilde "$dir")"
		else
			mkdir -p "$dir"
			say "  created   $(tilde "$dir")"
		fi
	done
}

link_one() {
	local name="$1"
	local src="$DOTFILES/$name"
	local dst="$HOME/.$name"

	if [ ! -e "$src" ]; then
		fail "$name is listed in LINKS but is not in $(tilde "$DOTFILES")"
		return 0
	fi
	if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
		say "  ok        $(tilde "$dst")"
		return 0
	fi
	if [ -e "$dst" ] || [ -L "$dst" ]; then
		if ! should_replace "$dst"; then
			if [ -t 0 ]; then
				say "  skipped   $(tilde "$dst") (left as it is)"
			else
				say "  skipped   $(tilde "$dst") (exists, and there is no terminal to ask on: pass --yes to replace it)"
			fi
			SKIPPED=$((SKIPPED + 1))
			return 0
		fi
		backup "$dst"
	fi
	if [ "$DRY_RUN" -eq 1 ]; then
		say "  would link $(tilde "$dst") -> $(tilde "$src")"
	else
		ln -s "$src" "$dst"
		say "  linked    $(tilde "$dst")"
	fi
}

# Remove symlinks that point into this repo but are no longer in LINKS: what
# an earlier installer left behind (~/.brew, ~/.zlogin, the oh-my-zsh theme).
# Only symlinks are removed, so no file content is lost.
prune_stale_links() {
	local link target name keep found=0
	for link in "$HOME"/.* "$HOME/.oh-my-zsh/custom"/* "$HOME/.oh-my-zsh/custom/plugins"/*; do
		[ -L "$link" ] || continue
		target="$(readlink "$link")"
		case "$target" in
			"$DOTFILES"/*) ;;
			*) continue ;;
		esac
		keep=0
		for name in "${LINKS[@]}"; do
			if [ "$link" = "$HOME/.$name" ] && [ "$target" = "$DOTFILES/$name" ]; then
				keep=1
				break
			fi
		done
		if [ "$keep" -eq 1 ]; then
			continue
		fi
		found=1
		if [ "$DRY_RUN" -eq 1 ]; then
			say "  would remove $(tilde "$link") -> $(tilde "$target")"
		else
			rm "$link"
			say "  removed   $(tilde "$link") -> $(tilde "$target")"
		fi
	done
	if [ "$found" -eq 0 ]; then
		say "  ok        none"
	fi
}

# gitconfig includes per-project identity files that live outside this repo.
# A missing one is skipped by git without a word, and commits in that project
# then go out under the default identity.
check_git_includes() {
	local key value path found=0
	while read -r key value; do
		[ -n "$value" ] || continue
		found=1
		path="$value"
		# shellcheck disable=SC2088  # git stores the path with a literal ~/
		case "$path" in
			"~/"*) path="$HOME/${path#"~/"}" ;;
		esac
		if [ -e "$path" ]; then
			say "  ok        gitconfig include $value"
		else
			warn "gitconfig includes $value, which is not on this Mac (${key%.path})"
		fi
	done < <(git config --file "$DOTFILES/gitconfig" --get-regexp '^include(if)?\..*path$' 2>/dev/null || true)
	if [ "$found" -eq 0 ]; then
		say "  ok        gitconfig has no includes"
	fi
}

# Put brew on PATH for this run when it is installed but the shell profile
# that normally does it has not been linked yet.
find_brew() {
	if command -v brew >/dev/null 2>&1; then
		return 0
	fi
	local candidate
	for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
		if [ -x "$candidate" ]; then
			eval "$("$candidate" shellenv)"
			return 0
		fi
	done
	return 1
}

setup_homebrew() {
	step "Homebrew"
	if [ "$(uname -s)" != "Darwin" ]; then
		say "  skipped   not macOS"
		return 0
	fi
	if find_brew; then
		say "  ok        $(command -v brew)"
	elif ! confirm "Install Homebrew?"; then
		say "  skipped   Homebrew, and the Brewfile that needs it"
		return 0
	elif [ "$DRY_RUN" -eq 1 ]; then
		say "  would install Homebrew with its installer from https://brew.sh"
	else
		/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" ||
			{ fail "the Homebrew installer exited with an error"; return 0; }
		find_brew || { fail "Homebrew was installed but brew is not on PATH"; return 0; }
	fi

	if ! confirm "Install the packages in Brewfile?"; then
		say "  skipped   Brewfile"
	elif [ "$DRY_RUN" -eq 1 ]; then
		say "  would run brew bundle install --no-upgrade --file=$(tilde "$DOTFILES/Brewfile")"
	else
		# --no-upgrade: install what is missing and leave upgrades to `brew upgrade`.
		if brew bundle install --no-upgrade --file="$DOTFILES/Brewfile"; then
			:
		elif [ -t 0 ]; then
			fail "brew bundle reported errors: see its output above"
		else
			# Some casks need sudo, which cannot ask for a password here.
			fail "brew bundle reported errors: if sudo could not ask for a password, run ./install.sh again from a terminal"
		fi
	fi
}

setup_oh_my_zsh() {
	step "oh-my-zsh"
	if [ -d "$HOME/.oh-my-zsh" ]; then
		say "  ok        ~/.oh-my-zsh"
	elif ! confirm "Install oh-my-zsh? zshrc loads it"; then
		say "  skipped   oh-my-zsh (zshrc still works, with a plain prompt)"
	elif [ "$DRY_RUN" -eq 1 ]; then
		say "  would clone https://github.com/ohmyzsh/ohmyzsh.git to ~/.oh-my-zsh"
	else
		git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" ||
			fail "could not clone oh-my-zsh"
	fi
}

# Anthropic's own installer, not a Homebrew cask: it needs no Node and the
# binary it puts in ~/.local/bin keeps itself up to date.
setup_claude_code() {
	step "Claude Code"
	if command -v claude >/dev/null 2>&1; then
		say "  ok        $(command -v claude)"
	elif [ -x "$HOME/.local/bin/claude" ]; then
		say "  ok        ~/.local/bin/claude"
	elif ! confirm "Install Claude Code with Anthropic's installer?"; then
		say "  skipped   Claude Code"
	elif [ "$DRY_RUN" -eq 1 ]; then
		say "  would run the installer from https://claude.ai/install.sh"
	else
		curl -fsSL https://claude.ai/install.sh | bash ||
			fail "the Claude Code installer exited with an error"
	fi
}

setup_login_shell() {
	step "Login shell"
	case "${SHELL:-}" in
		*/zsh)
			say "  ok        $SHELL"
			return 0
			;;
	esac
	if ! confirm "Switch the login shell from ${SHELL:-unknown} to /bin/zsh?"; then
		say "  skipped   login shell stays ${SHELL:-unknown}"
	elif [ "$DRY_RUN" -eq 1 ]; then
		say "  would run chsh -s /bin/zsh"
	else
		chsh -s /bin/zsh || fail "chsh could not switch the login shell"
	fi
}

main() {
	while [ $# -gt 0 ]; do
		case "$1" in
			-n|--dry-run) DRY_RUN=1 ;;
			-y|--yes) ASSUME_YES=1 ;;
			-l|--links) LINKS_ONLY=1 ;;
			-h|--help) usage; exit 0 ;;
			*)
				printf 'install.sh: unknown option %s\n\n' "$1" >&2
				usage >&2
				exit 2
				;;
		esac
		shift
	done

	if [ "$DRY_RUN" -eq 1 ]; then
		say "dotfiles in $(tilde "$DOTFILES") (dry run: nothing will change)"
	else
		say "dotfiles in $(tilde "$DOTFILES")"
	fi

	# Links come first: they are the part that needs answers, and they do not
	# depend on anything the later steps install.
	step "Directories"
	make_dirs

	step "Links"
	local name
	for name in "${LINKS[@]}"; do
		link_one "$name"
	done

	step "Stale links"
	prune_stale_links

	step "Checks"
	check_git_includes

	if [ "$LINKS_ONLY" -eq 0 ]; then
		setup_homebrew
		setup_oh_my_zsh
		setup_claude_code
		setup_login_shell
	fi

	step "Result"
	say "  $FAILED failed, $WARNINGS warnings, $SKIPPED skipped"
	if [ "$DRY_RUN" -eq 0 ]; then
		say "  open a new terminal, or run: exec zsh -l"
	fi
	if [ "$FAILED" -gt 0 ]; then
		exit 1
	fi
}

main "$@"
