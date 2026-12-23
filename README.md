# Dotfiles

Shared configs live in `common/`, OS-specific ones in `macos/` and `linux/`.
Each folder inside them is a GNU Stow package laid out like `$HOME`.

| Where          | Install                         |
| -------------- | ------------------------------- |
| macOS          | `./install.sh` (Homebrew + Brewfile, then links) |
| Linux desktop  | `./install.sh`                  |
| Dev container  | Automatic: set VS Code `dotfiles.repository` to `davidjwi/Dotfiles` |
| Windows        | `./install.ps1`                 |

Existing files are moved to `*.bak` before linking. Undo a package with
`stow -D -d common -t ~ <package>`.

## Dev containers

`devcontainer/base/` is a shared image with zsh, git, mise, Node and Claude Code.
Its firewall allows only GitHub, npm, PyPI, VS Code and Anthropic by default.

1. Build the image with `./devcontainer/build.sh`. Repeat monthly to update it.
2. Copy `devcontainer/templates/base/devcontainer.json` to `.devcontainer/` in a project.
3. In VS Code, run **Dev Containers: Reopen in Container**.

To allow more hosts, set `FIREWALL_EXTRA_DOMAINS` in the project's `containerEnv` and
rebuild. There is no general `sudo` inside; for system packages, use a project
Dockerfile that starts with `FROM devbase:latest` and `USER root`.
