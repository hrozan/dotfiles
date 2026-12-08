# Dotfiles 👷🏻‍♂️

Configuration for my development environment, and the way it is synced onto my
personal and work machines. The repo is the source of truth: the files here are
symlinked into place, so editing one changes the live config immediately.

> **This repo is public.** Everything committed is published, including at
> <https://hrozan.github.io/dotfiles/>. See [Never commit](#never-commit).

## Fresh machine

```bash
git clone https://github.com/hrozan/dotfiles.git ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

`bootstrap.sh` is idempotent and runs six steps: Homebrew → rustup → packages
from the `Brewfile` → symlinks via `install.sh` → the Neovim config (its own
repo) → the two zsh plugins. Afterwards:

```bash
gh auth login          # not stored here: that file holds a token
exec zsh               # or just open a new terminal
```

## Day to day

```bash
./install.sh                # (re)create the symlinks; idempotent, safe to re-run
./install.sh --dry-run      # show what it would change, write nothing
./install.sh --check        # is this machine in sync? exits 1 if not
brew bundle install         # restore packages after editing the Brewfile
brew bundle dump --force    # record newly installed packages (then re-prune, below)
```

`--check` verifies the symlinks (including ones a tool has quietly replaced
with a real file), the `Brewfile` formulae and casks, the fonts `kitty.conf`
pins, the Neovim checkout, and that no credential file has become tracked.

## What is tracked

| File | Symlinked to |
| --- | --- |
| `zshrc.sh` | `~/.zshrc` |
| `zshenv.sh` | `~/.zshenv` |
| `.gitconfig` | `~/.gitconfig` |
| `.ideavimrc` | `~/.ideavimrc` |
| `kitty.conf` | `~/.config/kitty/kitty.conf` |
| `starship.toml` | `~/.config/starship.toml` |
| `leaf/config.toml` | `~/.config/leaf/config.toml` |
| `leaf/themes/moonfly.toml` | `~/.config/leaf/themes/moonfly.toml` |

`Brewfile` pins the packages. `Powershell.ps1` is for Windows and is not
linked on macOS. `wez-term/` is kept as a backup but not linked either —
wezterm is not installed here. `index.md` is the page published by GitHub Pages, and
`CLAUDE.md` is guidance for AI agents working in this repo.

Adding a config file means putting it here **and** adding it to the `TARGETS`
list in `install.sh`, or it will never be linked.

## Machine-specific settings

The tracked files are meant to be identical on every machine. Anything that
differs between the personal and the work machine goes in one of these, which
live in `$HOME` and are deliberately not in this repo, so a `git pull` can
never conflict. zsh and git ignore each one silently when it is absent, so a
fresh machine needs none of them.

| File | Applies | Use for |
| --- | --- | --- |
| `~/.zshrc.local` | sourced by `zshrc.sh` | PATH, proxies, internal registries, work aliases |
| `~/.gitconfig.local` | always | the git identity of a whole machine |
| `~/.gitconfig-work` | only inside the `includeIf` trees in `.gitconfig` | the git identity when work and personal repos share a machine |

Templates: `zshrc.local.example` and `gitconfig-work.example`. `./install.sh`
reports which of the three a machine has.

On a work machine, copy `gitconfig-work.example` to `~/.gitconfig.local` and
set the work email there — personal commits then cannot carry it, and work
commits cannot carry the personal one.

## Never commit

- `~/.config/gh/hosts.yml` — gh's host entry, and its token when the system
  keyring is unavailable
- `~/.config/github-copilot/`, `~/.config/1Password/`
- `~/.ssh/`, `~/.gnupg/`, `~/.aws/`
- `~/.npmrc`, `~/.netrc`
- the three machine-local override files above

`.gitignore` guards against a stray copy inside the repo, and
`./install.sh --check` fails if any of them become tracked. Neither is a
substitute for reading a file before adding it.

## Not in this repo

- **Neovim** — its own repo, [hrozan/nvim](https://github.com/hrozan/nvim),
  cloned to `~/.config/nvim` by `bootstrap.sh`.
- **btop, ghostty, zed** — out of scope on purpose. `brew bundle dump --force`
  re-adds them to the `Brewfile` if they are installed locally; prune them
  again before committing.
- **atuin, cagent, opencode** — leftover config directories for tools that are
  not installed, or that keep no real configuration.
- **gh and Claude Code settings** — `~/.config/gh/config.yml` and
  `~/.claude/settings.json` were tracked for a while and are not any more. Both
  tools rewrite their own config, and neither is worth syncing between
  machines; they stay as plain local files.
