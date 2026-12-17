# Packages for a new Mac. Applied by ./install.sh, or directly with:
#   brew bundle install --file=Brewfile
#
# An app that was already installed by hand (Docker, VS Code, ChatGPT) is
# adopted by Homebrew, not installed a second time.
#
# Claude Code is not here on purpose: install.sh uses Anthropic's installer,
# which keeps the binary up to date without `brew upgrade`.

# Shell and git
brew "git"
brew "git-lfs"      # gitconfig's lfs filter fails without it
brew "gh"           # GitHub CLI: what coding agents use for PRs and issues
brew "jq"
brew "ripgrep"
brew "fd"
brew "tree"
brew "wget"
brew "shellcheck"   # lints install.sh and any shell an agent writes

# Runtimes that agents and MCP servers launch
brew "node"         # npx
brew "uv"           # uvx, Python tools and virtualenvs
brew "asdf"         # per-project versions; its shims go first on PATH (exports)

# Docker
cask "docker-desktop"   # engine, compose, kubectl, `docker model`, `docker mcp`, `docker agent`
brew "lazydocker"       # terminal UI for containers and their logs
brew "dive"             # see what each image layer adds
brew "hadolint"         # Dockerfile linter

# AI apps
cask "chatgpt"
cask "visual-studio-code"

# Cloud and data, used by aliases and exports
brew "awscli"       # the AWS_PROFILE aliases
brew "libpq"        # psql and pg_dump without a Postgres server
brew "cloudflared"  # Cloudflare tunnels
