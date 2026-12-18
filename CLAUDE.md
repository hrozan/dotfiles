# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Personal dotfiles for Higor Rozan's development environment: a backup of the configs, and the way they are synced onto a personal and a work machine. There is no build, no test suite and no linter — the repo is the source of truth for a handful of config files that are **symlinked** into their expected locations by `install.sh`.

Consequence: editing a file here changes the live configuration immediately. There is nothing to "deploy", but a broken edit breaks the shell or terminal on the next launch, so validate (below) before considering a change done.

## Symlinks into the repo (verified live)

| Repo file | Linked from | Status |
| --- | --- | --- |
| `zshrc.sh` | `~/.zshrc` | symlinked |
| `zshenv.sh` | `~/.zshenv` | symlinked (read by *every* zsh, before `zshrc.sh`) |
| `kitty.conf` | `~/.config/kitty/kitty.conf` | symlinked |
| `ghostty/config` | `~/.config/ghostty/config` | symlinked |
| `starship.toml` | `~/.config/starship.toml` | symlinked |
| `leaf/config.toml` | `~/.config/leaf/config.toml` | symlinked |
| `leaf/themes/moonfly.toml` | `~/.config/leaf/themes/moonfly.toml` | symlinked |
| `rex/init.lua` | `~/.config/rex/init.lua` | symlinked |
| `rex/themes/moonfly.conf` | `~/.config/rex/themes/moonfly.conf` | symlinked |
| `rex/apply-appearance.sh` | `~/.config/rex/apply-appearance.sh` | symlinked (a script, not a config) |
| `.gitconfig` | `~/.gitconfig` | symlinked |
| `.ideavimrc` | `~/.ideavimrc` | symlinked |
| `Powershell.ps1` | Windows `$PROFILE` | Windows-only, dormant on this machine |

`run install.sh` after adding a config file to the repo — and add it to the `link` list in that script, or it is backed up but never linked.

**Not in this repo, on purpose:**

- The Neovim config is its own repo (`github.com/hrozan/nvim`, cloned to `~/.config/nvim` by `bootstrap.sh`).
- `btop` and `zed` configs are out of scope.
- `~/.config/gh/config.yml` and `~/.claude/settings.json` were tracked until they were dropped on purpose: both tools rewrite their own config, and neither is worth syncing. Don't re-add them.
- Nothing python is tracked or installed by the `Brewfile` any more (pyenv, pyenv-virtualenv, pipx, jupyterlab), and `zshrc.sh` no longer initialises pyenv. `duti`, `visual-studio-code` and `create-tauri-app` are likewise out.
- `wez-term/` is tracked (it came from `main`) but deliberately **not** linked by `install.sh`: wezterm is not installed, and there is no `~/.config/wezterm`. It is a backup, not part of the sync, so `--check` says nothing about it.
- `~/.config/atuin` and `~/.config/cagent` are leftovers from tools that are not installed; `~/.config/opencode` holds only a plugin `package.json`. Nothing there is worth tracking — don't "helpfully" add them.

**This repo is public.** It publishes <https://hrozan.github.io/dotfiles/>, so everything committed is published. Before adding any file, read it and check for credentials. Never add `~/.config/gh/hosts.yml`, `~/.config/github-copilot/`, `~/.config/1Password/`, `~/.ssh/`, `~/.gnupg/`, `~/.aws/`, `~/.npmrc` or `~/.netrc`; `.gitignore` guards against a stray copy, and `_config.yml` keeps the published site to `index.md` alone.

A tool that rewrites its own config (`gh config set`, Claude Code's `/config`) may replace the symlink with a regular file. Nothing breaks and nothing is lost — `--check` reports it as `a real file, not a link`, and the next `./install.sh` backs that file up and relinks.

`--check` reports symlinks (missing, drifted, or replaced by a real file), Brewfile formulae and casks, the fonts `kitty.conf` pins, Rex's appearance preferences, the Neovim checkout, and whether any credential file has become tracked. It never writes anything, and exits 1 on any problem, so it is safe in a pre-commit hook or CI. The Brewfile scan deliberately compares against `brew list` rather than calling `brew bundle check`, which aborts outright if the `npm` entry's node install is broken; cargo and npm entries are therefore not covered.

The font check resolves each `postscript_name=` pin to a font file, treating `Name_Bold` as a variable-font instance of `Name`. It cannot verify that kitty itself resolves the instance — only `kitty +list-fonts --psnames`, which needs a terminal, can do that.

**`install.sh` with no recognised flag links.** It rejects unknown options with exit 2 rather than falling through to linking — a copy of this script run from elsewhere will happily repoint every symlink at wherever that copy lives, so never run a copy in linking mode just to test it; use `--check`.

## Commands

```bash
./bootstrap.sh              # fresh machine: homebrew -> rustup -> Brewfile -> links -> nvim -> zsh plugins
./install.sh                # (re)create the symlinks; idempotent
./install.sh --dry-run      # show what install.sh would change, write nothing
./install.sh --check        # is this machine in sync? exits 1 if not
brew bundle install --file=Brewfile    # restore packages
brew bundle check  --file=Brewfile     # what is missing on this machine
```

Validating a change:

```bash
zsh -n zshrc.sh          # syntax-check the shell config without sourcing it
bash -n install.sh       # same for the scripts
exec zsh                 # reload the shell (or source ~/.zshrc)
git config --list        # confirm git picks up .gitconfig changes
```

A config-only edit can be smoke-tested in isolation, without touching the live
shell, by pointing `ZDOTDIR` at a copy:

```bash
mkdir -p /tmp/zt && cp zshrc.sh /tmp/zt/.zshrc && ZDOTDIR=/tmp/zt zsh -i -c true
```

Two `can't change option: zle` warnings from that command are expected and
harmless — `fzf` and zsh-syntax-highlighting both want `zle`, which a non-tty
shell has no use for.

`brew bundle dump --force` re-adds `btop` and `zed` if they are
installed locally; prune them again before committing.

Ghostty validates its own config and exits 1, naming the offending line:

```bash
ghostty +validate-config --config-file=ghostty/config
```

`kitty` 0.49 has no config-check flag (`--debug-config` was removed). Reload and surface parse warnings from inside kitty with `load_config_file`: **ctrl+shift+f5**, or **⌃⌘,** on macOS. Bad directives are reported in a kitty warning window, not on stderr.

## Machine-local overrides (personal vs. work)

The tracked files are meant to be **byte-identical on every machine**; anything host-specific goes in one of three files that live in `$HOME` and are deliberately not in this repo, so a `git pull` can never conflict. zsh and git both ignore them silently when absent, so a fresh machine needs none of them.

| File | Applies | For |
| --- | --- | --- |
| `~/.zshrc.local` | sourced by `zshrc.sh` | PATH, proxies, internal registries, work-only aliases |
| `~/.gitconfig.local` | always, via `[include]` | the git identity of a whole machine |
| `~/.gitconfig-work` | only inside the `includeIf "gitdir:"` trees at the bottom of `.gitconfig` (`~/work/`, `~/Github/work/`) | the git identity when work and personal repos share a machine |

`zshrc.local.example` and `gitconfig-work.example` are the templates; `./install.sh` reports which overrides a machine has and prints the `cp` to create the missing ones. Order matters in `.gitconfig`: the include blocks sit at the end so they win over the personal `[user]` above them. Repos live in `~/Github`, and there is no `~/work` on the personal machine — adjust the `gitdir` patterns when the work machine's layout is known.

Do not add machine-specific values to a tracked file, and do not commit the override files themselves; `.gitignore` guards against a stray copy inside the repo.

## Platform split to keep in mind

The configs target **macOS + Homebrew** (`/opt/homebrew` paths, `macos_titlebar_color`, `cmd+*` key maps), while `index.md` documents the original **Manjaro/`yay`** bootstrap. The two are not kept in sync; treat `index.md` as historical setup notes unless asked to update them.

`_config.yml` (Jekyll `remote_theme`) exists only so GitHub Pages publishes `index.md` as a web page. Editing `index.md` edits that published page.

## zshrc.sh structure

Deliberately framework-free (no oh-my-zsh sourcing of `oh-my-zsh.sh`), but it still sources two plugins out of an existing `~/.oh-my-zsh` checkout: `plugins/z/z.plugin.zsh` and `custom/plugins/zsh-syntax-highlighting`. Both are guarded by `[[ -f ... ]]`, so a missing checkout degrades silently.

Order matters in three places:

- `compinit` runs cached (`-C`) unless `~/.zcompdump` is older than 24h — don't replace it with a plain `compinit`.
- nvm is **lazy**: `nvm`, `node`, `npm`, `npx` and `yarn` are shell functions that unset themselves, source nvm, then re-dispatch. Anything that calls node tooling at startup defeats this. `NVM_DIR` is `~/.nvm` and the scripts are sourced from `$BREW_PREFIX/opt/nvm` — do not collapse the two: Homebrew's own caveat warns that an `NVM_DIR` inside its prefix is destroyed when the formula is upgraded. The bash completion nvm ships needs `bashcompinit` loaded first, or zsh errors with `compdef: _comps: assignment to invalid subscript range`.
- `~/.zshrc.local` is sourced near the end, then zsh-syntax-highlighting **last**.

Paths are resolved through `$BREW_PREFIX` (probed by `stat`, not by running `brew --prefix`, to keep startup subprocess-free) and `$HOME`, so the file works on Apple silicon, Intel and Linuxbrew, and on a machine with a different username. Keep it that way — no `/opt/homebrew` or `/Users/hrozan` literals.

Known wart: Docker Desktop appends its own block (an `fpath` line plus an unguarded `compinit`) to the end of this file when it updates, which undoes the cached-`compinit` optimization. The Docker completions `fpath` is already handled portably in the completion section, so just delete the appended block.

## kitty.conf structure

- **Theme**: Moonfly, hand-inlined rather than using kitty's `include`. It is chosen to match the Neovim colorscheme from the same upstream — change both together or they drift.
- **Fonts**: Cascadia Code NF is a variable font, so each style is pinned by `postscript_name=` and `font_features ... +calt` is repeated per instance. Switching fonts means revisiting all eight of those lines.
- **`cmd+shift+t`** (right-side panel) is a `combine :` that first runs `goto_layout splits`, because `--location=vsplit` is only honoured by the `splits` layout. `enabled_layouts` is intentionally unset (= all layouts available); setting it without including `splits` breaks this binding.
- Tab bindings assume the index is visible — `tab_title_template` prints `{index}:` so that `cmd+1..9` → `goto_tab N` is unambiguous. Keep them consistent.

## leaf/ structure

- `leaf` is the terminal Markdown viewer (Homebrew formula `leaf-markdown-viewer`; the `leaf` formula is an unrelated reloader).
- Files are linked one by one, not the whole `~/.config/leaf` directory, so untracked themes there (e.g. an old `catppuccin-mocha.toml`) stay local.
- `themes/moonfly.toml` is the third place Moonfly lives, after `kitty.conf` and the Neovim colorscheme. Its Markdown colors follow Moonfly's `@markup.*` treesitter groups; change it together with the other two.
- `config.toml` selects it by name (`theme = "moonfly"`), which leaf resolves from `~/.config/leaf/themes/`. leaf only ships syntect's built-in syntax themes, so fenced code keeps `base16-ocean.dark`.
- Validate a theme edit without touching the live config: `XDG_CONFIG_HOME=<tmp dir with leaf/ symlinked> leaf --inline ansi file.md`. A bad color value makes leaf exit with an error, but a misspelt key is silently ignored (the base preset's color shows instead), so check key names against upstream's `gruvbox.toml`.

## rex/ structure

Rex splits its configuration in two, and only one half is a file, so a symlink
alone does **not** sync a machine.

- `init.lua` is read by the Rex **server** (`rex config check` shows what loaded,
  `rex config reload` re-reads it). It binds keys with `rex.bind`.
- `apply-appearance.sh` pushes font, theme, padding, cursor and pane borders in
  over the control socket, because the Mac app keeps them in
  `~/Library/Preferences/com.superlogical.rex.plist`, not in `init.lua`. It is
  idempotent; `install.sh --check` verifies the result.
- `themes/moonfly.conf` is Moonfly in **Ghostty's** palette format, which is what
  `client.theme.import` reads. It is the fourth place Moonfly lives, after
  `kitty.conf`, `ghostty/config` and `leaf/themes/moonfly.toml` — plus the Neovim
  colorscheme. Change them together or they drift.

Hard-won details, each of which cost a debugging session once:

- **Remote Control** (Settings > General) must be ON or every `client.setting.*`
  call is refused with *"Rex.app is not accepting actions"*, and the script, which
  runs under `set -e`, dies on the first one.
- **Every import creates a new theme.** `client.theme.import` names them
  `Imported Theme`, `Imported Theme 2`, ... and ignores a `name =` key in the
  `.conf`; there is no action to delete one. Hence the script imports only when
  the first is missing. Duplicates can only be pruned by rewriting
  `Workspace.customThemes` in the plist **while the app is quit** — cfprefsd
  overwrites the edit otherwise. That key is Data holding JSON, so `defaults read`
  prints a hex blob: decode it with `plistlib`, don't grep it.
- **The theme settings take the theme's name**, i.e. `Imported Theme`, never
  `moonfly` and never the `custom-<UUID>` id.
- **The light slot only accepts a light theme.** Moonfly is dark, so
  `themes.light.palette` refuses it by name *and* by id; the appearance is pinned
  to `dark` instead, which means the light slot is never reached.
- **Several settings are enums, not colors**: `bold_italic` takes
  `both|bold_only|italic_only|neither`, the selection colors take
  `theme|cell_foreground|cell_background` (kitty's hex values ride along in the
  imported theme, so `theme` is right), and `active_border_color` takes a palette
  name such as `blue`, which resolves to Moonfly's `color4` `#80a0ff`.
- **Pick the client by ID, not label.** `rex client ls` prints `CLIENT` as
  `Rex 1.0.1`, two whitespace-separated fields, so a fixed column index is wrong;
  and after an app restart the old entry keeps the same label with
  `(connection lost)`, which makes the label ambiguous.
- Rex is **not in Homebrew**: the `rex` formula is Rexify, an unrelated remote
  execution tool, exactly like the `leaf` formula trap above. It is installed by
  hand, so `bootstrap.sh` does not install it and `--check` skips cleanly when
  `/Applications/Rex.app` is absent.
- `rex.bind` uses modifier order `shift+cmd+...`, as the existing bindings show.

## Commit conventions

Short imperative subjects, no prefix scheme enforced (`Add cmd+shift+t to open a right-side panel`, `Fix docker setup commands`); some older commits use `feat:`. Work happens on topic branches off `main` and lands via pull request.
