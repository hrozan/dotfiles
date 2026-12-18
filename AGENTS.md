# Repository Guidelines

## Project structure

This repository synchronizes personal and work environments through symlinks.
Edits to linked files can affect the next shell or terminal session immediately.

- Keep shared shell settings in `zshrc.sh`. Reserve `zshenv.sh` for settings needed by every Zsh process, including scripts.
- Root files include `.gitconfig`, `kitty.conf`, and `starship.toml`. Terminal-specific files live in `ghostty/`, `leaf/`, and `rex/`. Leaf and Rex each store Moonfly assets under `themes/`.
- Keep `wez-term/` as an unlinked backup. Neovim has a separate repository.

## Setup and development

- Run `./bootstrap.sh` on a fresh Mac to install Homebrew packages from `Brewfile`, link configs, and set up Neovim and Zsh plugins.
- Add each new managed file to the `TARGETS` array in `install.sh`, following the existing `"repo/path:$HOME/destination"` format.
- Preview changes with `./install.sh --dry-run`. Run `./install.sh` to apply them. The installer moves existing regular files to timestamped backups.

## Style and local configuration

Use two-space indentation in Bash scripts, quote path expansions, and follow each application's native config format. Keep Zsh syntax highlighting last in `zshrc.sh`.

Keep credentials, internal hosts, and work identities out of Git. Use
`zshrc.local.example` and `gitconfig-work.example` as templates for
`~/.zshrc.local` and `~/.gitconfig-work`. Keep Git includes at the end of
`.gitconfig` so local values take precedence.

## Validation

There is no build step, automated test suite, or coverage target.

- Check each changed shell file with its interpreter, for example `zsh -n zshrc.sh` or `bash -n install.sh`.
- Run `markdownlint AGENTS.md` for this guide. The repository rules live in `.markdownlint.json`.
- Run `./install.sh --check` to detect missing or drifted links. Open a fresh session to verify changed prompts, themes, or shortcuts.

## Commits and pull requests

Branch from `main` and open a pull request. Use short imperative subjects such as
`Track the Ghostty config`. No prefix is required. Describe the affected tools,
list checks performed, and flag any setup steps needed on the other machine.
