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

`devcontainer/templates/` holds starter `devcontainer.json` files to copy into projects.
