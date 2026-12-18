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
pins, Rex's appearance preferences, the Neovim checkout, and that no credential
file has become tracked.

## What is tracked

| File | Symlinked to |
| --- | --- |
| `zshrc.sh` | `~/.zshrc` |
| `zshenv.sh` | `~/.zshenv` |
| `.gitconfig` | `~/.gitconfig` |
| `.ideavimrc` | `~/.ideavimrc` |
| `kitty.conf` | `~/.config/kitty/kitty.conf` |
| `ghostty/config` | `~/.config/ghostty/config` |
| `starship.toml` | `~/.config/starship.toml` |
| `leaf/config.toml` | `~/.config/leaf/config.toml` |
| `leaf/themes/moonfly.toml` | `~/.config/leaf/themes/moonfly.toml` |
| `rex/init.lua` | `~/.config/rex/init.lua` |
| `rex/themes/moonfly.conf` | `~/.config/rex/themes/moonfly.conf` |
| `rex/apply-appearance.sh` | `~/.config/rex/apply-appearance.sh` |

`Brewfile` pins the packages. `Powershell.ps1` is for Windows and is not
linked on macOS. `wez-term/` is kept as a backup but not linked either —
wezterm is not installed here. `index.html` is the page published by GitHub Pages.
`setup.md` preserves manual setup notes, and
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

## Rex

Rex is a terminal multiplexer with a Mac app (bundle id `com.superlogical.rex`).
Its config splits in two, and only one half is a file:

- **`rex/init.lua`** — key bindings, read by the Rex *server*. Symlinked like
  everything else, so `./install.sh` is all a new machine needs. Apply an edit
  without restarting: `rex config reload`; inspect what loaded: `rex config check`.
- **`rex/apply-appearance.sh`** — font, theme, padding, cursor and pane borders.
  Rex 1.0.1 keeps these in the *app's* preferences, not in `init.lua`, so no
  symlink can carry them. The script pushes each one in over Rex's control
  socket, and it is idempotent.

On a new machine:

```bash
./install.sh                        # links init.lua + the theme
# install Rex, launch it once, then turn ON Settings > General > Remote Control
~/.config/rex/apply-appearance.sh   # font, theme, padding, borders
```

**Remote Control must be on**, or every setting is refused with *"Rex.app is not
accepting actions"* and the script stops at the first one. `./install.sh --check`
reports whether the appearance actually landed, since symlinks cannot prove it.

Rex is **not in Homebrew** — the `rex` formula is [Rexify](https://www.rexify.org),
an unrelated remote-execution tool, so there is no `Brewfile` entry and the app
is installed by hand.

Carried over from `kitty.conf`, with what Rex 1.0.1 cannot do dropped: the
powerline tab bar and `tab_title_template`, `macos_titlebar_color`, and the
`cmd+shift+e` tab picker. The light theme slot is left on Rex's stock
`merino-light` because it only accepts a *light* theme and Moonfly is dark; the
appearance is pinned to `dark` instead, so that slot is never reached.

## Not in this repo

- **Neovim** — its own repo, [hrozan/nvim](https://github.com/hrozan/nvim),
  cloned to `~/.config/nvim` by `bootstrap.sh`.
- **btop, zed** — out of scope on purpose. `brew bundle dump --force`
  re-adds them to the `Brewfile` if they are installed locally;
  prune them again before committing.
- **atuin, cagent, opencode** — leftover config directories for tools that are
  not installed, or that keep no real configuration.
- **gh and Claude Code settings** — `~/.config/gh/config.yml` and
  `~/.claude/settings.json` were tracked for a while and are not any more. Both
  tools rewrite their own config, and neither is worth syncing between
  machines; they stay as plain local files.
