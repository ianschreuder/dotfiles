# Packages for a new Mac. Applied by ./install.sh, or directly with:
#   brew bundle install --file=Brewfile
#
# The three apps are installed only where they are missing. One that is already
# in /Applications is left alone: for Homebrew to take it over it has to
# rewrite the app bundle, which needs sudo and which macOS blocks, and these
# apps update themselves anyway.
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
# Docker Desktop: engine, compose, kubectl, `docker model`, `docker mcp`, `docker agent`
cask "docker-desktop" unless File.exist?("/Applications/Docker.app")
brew "lazydocker"       # terminal UI for containers and their logs
brew "dive"             # see what each image layer adds
brew "hadolint"         # Dockerfile linter

# AI apps
cask "chatgpt" unless File.exist?("/Applications/ChatGPT.app")
cask "visual-studio-code" unless File.exist?("/Applications/Visual Studio Code.app")

# Cloud and data, used by aliases and exports
brew "awscli"       # the AWS_PROFILE aliases
brew "libpq"        # psql and pg_dump without a Postgres server
brew "cloudflared"  # Cloudflare tunnels
