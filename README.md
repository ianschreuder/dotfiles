# dotfiles

Shell, git and vim configuration for a Mac used for AI-assisted and Docker-based development, with a bash script that sets up a new machine from it.

## Install

```bash
git clone git@github.com:ianschreuder/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run   # shows every change and makes none
./install.sh
```

`install.sh` links the dotfiles into `$HOME`, then offers to install Homebrew and the packages in `Brewfile`, oh-my-zsh, and Claude Code. It asks before replacing a file, moves the file it replaces to `~/.dotfiles-backup/<timestamp>/`, and removes links left by earlier versions of this repo. It can be run again at any time: finished steps are skipped. `./install.sh --help` lists the options; `--links` does the linking and nothing else.

## What is here

| File | What it holds |
|---|---|
| `install.sh` | The installer. `LINKS` at the top is the list of files it links: `name` here becomes `~/.name`. |
| `Brewfile` | Command-line tools and apps, each with the reason it is there. |
| `zshrc`, `zprofile` | zsh: oh-my-zsh, Homebrew on `PATH`, the `claude` profile wrapper. |
| `bash_profile`, `bashrc` | The same environment for anything that starts bash. |
| `exports` | `PATH` and environment variables, shared by zsh and bash. |
| `aliases` | Project shortcuts, the `dk*` Docker and Compose aliases, the Claude Code aliases. |
| `functions` | `dksh`, `dkl`, `dkstop`, `ask`, `listening`. |
| `gitconfig`, `gitignore_global`, `gitattributes` | git identity, aliases and the ignore rules applied to every repository. |
| `vimrc` | vim. |
| `osx` | A few macOS `defaults write` settings. Not linked: run it by hand with `bash osx`. |

## Settings for one machine, and secrets

`~/.extra` is loaded last by both shells and is not in this repo. API keys, tokens and anything that applies to one Mac only go there:

```bash
export ANTHROPIC_API_KEY="..."
```

## Changing things

- To add a dotfile, create it here, add its name to `LINKS` in `install.sh` and run `./install.sh --links`.
- `exports` and `functions` are read by both zsh and bash, so they stay plain `sh`.
- Coding agents run commands in this shell and inherit its aliases and functions, so none of them may take the name of a real command and change what it does.
- To check a change: `shellcheck install.sh` and `./install.sh --dry-run` both exit 0.

## Credits

Started from [Mathias Bynens's dotfiles](https://github.com/mathiasbynens/dotfiles); see `LICENSE-MIT.txt`.
