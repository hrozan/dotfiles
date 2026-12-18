#!/usr/bin/env bash
# Link this repo's configs into place, or check that a machine is in sync.
#
#   ./install.sh              link everything (idempotent)
#   ./install.sh --dry-run    show what linking would change, write nothing
#   ./install.sh --check      report whether this machine matches the repo,
#                             exit 1 if anything is missing or drifted
#
# A real file already at a target is moved aside to <target>.bak.<timestamp>.
# A symlink already pointing at this repo is left alone.

set -uo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d%H%M%S)"
MODE=link
linked=0 skipped=0 backed_up=0 problems=0

case "${1:-}" in
  --dry-run) MODE=dry ;;
  --check)   MODE=check ;;
  -h|--help) sed -n '2,11p' "$0" | cut -c3- ; exit 0 ;;
  "")        ;;
  *)         echo "unknown option: $1 (try --help)" >&2; exit 2 ;;
esac

# The one source of truth for what goes where: "<repo path>:<target>".
TARGETS=(
  "zshrc.sh:$HOME/.zshrc"
  "zshenv.sh:$HOME/.zshenv"
  ".gitconfig:$HOME/.gitconfig"
  ".ideavimrc:$HOME/.ideavimrc"
  "kitty.conf:$HOME/.config/kitty/kitty.conf"
  "ghostty/config:$HOME/.config/ghostty/config"
  "starship.toml:$HOME/.config/starship.toml"
  "leaf/config.toml:$HOME/.config/leaf/config.toml"
  "leaf/themes/moonfly.toml:$HOME/.config/leaf/themes/moonfly.toml"
  "rex/init.lua:$HOME/.config/rex/init.lua"
  "rex/themes/moonfly.conf:$HOME/.config/rex/themes/moonfly.conf"
  "rex/apply-appearance.sh:$HOME/.config/rex/apply-appearance.sh"
)

# Files that must never be committed to this repo, which is public.
SECRETS=(
  hosts.yml .credentials.json .netrc .npmrc
  id_rsa id_ed25519 .zshrc.local .gitconfig.local .gitconfig-work
)

say()  { printf '  %-34s %s\n' "$1" "$2"; }
tilde() { echo "${1/#$HOME/~}"; }
fail() { say "$1" "FAIL  $2"; problems=$((problems + 1)); }
head2() { printf '\n%s\n' "$1"; }
note() { printf '    - %s\n' "$1"; }

# --- linking ----------------------------------------------------------------
link_one() {
  local src="$DOTFILES/$1" target="$2" pretty; pretty="$(tilde "$2")"
  local run=run; [[ $MODE == dry ]] && run=:

  if [[ ! -e $src ]]; then
    say "$pretty" "SKIP (no $1 in repo)"; skipped=$((skipped + 1)); return
  fi
  if [[ -L $target ]]; then
    if [[ "$(readlink "$target")" == "$src" ]]; then
      say "$pretty" "ok"; skipped=$((skipped + 1)); return
    fi
    say "$pretty" "relink (was -> $(readlink "$target"))"
    $run rm "$target"
  elif [[ -e $target ]]; then
    say "$pretty" "backup -> $pretty.bak.$STAMP"
    $run mv "$target" "$target.bak.$STAMP"
    backed_up=$((backed_up + 1))
  else
    say "$pretty" "link"
  fi
  $run mkdir -p "$(dirname "$target")"
  $run ln -s "$src" "$target"
  linked=$((linked + 1))
}
run() { "$@"; }

# --- checking ---------------------------------------------------------------
check_links() {
  head2 "Symlinks"
  local entry src target pretty
  for entry in "${TARGETS[@]}"; do
    src="$DOTFILES/${entry%%:*}"; target="${entry#*:}"; pretty="$(tilde "$target")"
    if [[ ! -e $target && ! -L $target ]]; then
      fail "$pretty" "missing — run ./install.sh"
    elif [[ ! -L $target ]]; then
      fail "$pretty" "a real file, not a link — the owning tool rewrote it"
    elif [[ "$(readlink "$target")" != "$src" ]]; then
      fail "$pretty" "points at $(readlink "$target")"
    else
      say "$pretty" "ok"
    fi
  done
}

check_packages() {
  head2 "Packages (Brewfile)"
  if ! command -v brew >/dev/null 2>&1; then
    fail "homebrew" "not installed — run ./bootstrap.sh"; return
  fi
  local installed casks name missing=0
  installed="$(brew list --formula -1 2>/dev/null)"
  casks="$(brew list --cask -1 2>/dev/null)"
  while read -r name; do
    [[ -z $name ]] && continue
    grep -qxF "$name" <<<"$installed" || { fail "brew $name" "not installed"; missing=1; }
  done < <(sed -n 's/^brew "\([^"]*\)".*/\1/p' "$DOTFILES/Brewfile")
  while read -r name; do
    [[ -z $name ]] && continue
    grep -qxF "$name" <<<"$casks" || { fail "cask $name" "not installed"; missing=1; }
  done < <(sed -n 's/^cask "\([^"]*\)".*/\1/p' "$DOTFILES/Brewfile")
  [[ $missing -eq 0 ]] && say "all formulae and casks" "ok"
  note "cargo/npm entries not checked here; brew bundle check covers them"
}

check_fonts() {
  head2 "Fonts required by kitty.conf"
  local psname base inst file dir hit
  while read -r psname; do
    base="${psname%%_*}"          # CascadiaCodeNF-Regular_Bold -> CascadiaCodeNF-Regular
    inst="${psname#"$base"}"      # ...                          -> _Bold  (empty if none)
    hit=""
    for dir in "$HOME/Library/Fonts" /Library/Fonts; do
      [[ -d $dir ]] || continue
      for file in "$base.otf" "$base.ttf" "$base.ttc"; do
        [[ -f $dir/$file ]] && { hit="$file"; break 2; }
      done
    done
    if [[ -n $hit && -n $inst ]]; then
      say "$psname" "ok (${inst#_} instance of $hit)"
    elif [[ -n $hit ]]; then
      say "$psname" "ok ($hit)"
    else
      # No file named for the base: the family may still be installed under
      # another filename, which kitty can often still resolve.
      for dir in "$HOME/Library/Fonts" /Library/Fonts; do
        [[ -d $dir ]] || continue
        hit="$(ls "$dir" 2>/dev/null | grep -i -m1 "^${base%%-*}" || true)"
        [[ -n $hit ]] && break
      done
      if [[ -n $hit ]]; then
        say "$psname" "no $base.otf/.ttf; family present as $hit — verify in kitty"
      else
        fail "$psname" "font not installed — brew bundle install --file=Brewfile"
      fi
    fi
  done < <(sed -n 's/.*postscript_name=\([A-Za-z0-9_-]*\).*/\1/p' "$DOTFILES/kitty.conf" | sort -u)
  note "exact instance names need: kitty +list-fonts --psnames (requires a terminal)"
}

# Rex keeps font, theme, padding and cursor in the Mac app's preferences, not in
# init.lua, so a symlink cannot carry them: rex/apply-appearance.sh pushes them
# in over the control socket. That makes them the one part of this repo a fresh
# machine does NOT get from ./install.sh, hence this check.
check_rex() {
  head2 "Rex appearance (app preferences, not a symlink)"
  if [[ ! -d /Applications/Rex.app ]]; then
    say "Rex.app" "absent — nothing to check"
    note "not in Homebrew: the brew 'rex' formula is Rexify, an unrelated tool"
    return
  fi
  local prefs="$HOME/Library/Preferences/com.superlogical.rex.plist"
  if [[ ! -f $prefs ]]; then
    fail "Rex preferences" "not written yet — launch Rex once, then run rex/apply-appearance.sh"
    return
  fi
  local want_font="Cascadia Code NF" want_size=13
  local font size theme
  font="$(defaults read com.superlogical.rex Workspace.terminalFontName 2>/dev/null)"
  size="$(defaults read com.superlogical.rex Workspace.terminalFontPointSize 2>/dev/null)"
  theme="$(defaults read com.superlogical.rex Workspace.darkThemeID 2>/dev/null)"
  [[ $font == "$want_font" ]] && say "font family" "ok ($font)" \
    || fail "font family" "is '${font:-unset}', want '$want_font'"
  [[ ${size%%.*} == "$want_size" ]] && say "font size" "ok (${size%%.*})" \
    || fail "font size" "is '${size:-unset}', want $want_size"
  case "$theme" in
    custom-*) say "dark theme" "ok (imported custom theme)" ;;
    *)        fail "dark theme" "is '${theme:-unset}', want the imported Moonfly (custom-*)" ;;
  esac
  note "fix with: ~/.config/rex/apply-appearance.sh (needs Settings > General > Remote Control ON)"
}

check_nvim() {
  head2 "Neovim config (separate repo)"
  if [[ -d $HOME/.config/nvim/.git ]]; then
    say "~/.config/nvim" "ok ($(git -C "$HOME/.config/nvim" rev-parse --short HEAD 2>/dev/null))"
  else
    fail "~/.config/nvim" "not a git checkout — run ./bootstrap.sh"
  fi
}

check_secrets() {
  head2 "Secrets (this repo is public)"
  local pat hits all=""
  for pat in "${SECRETS[@]}"; do
    hits="$(git -C "$DOTFILES" ls-files -- "*$pat*" 2>/dev/null)"
    [[ -n $hits ]] && all+="$hits"$'\n'
  done
  if [[ -n ${all// /} && -n $(echo "$all" | tr -d '[:space:]') ]]; then
    echo "$all" | while read -r f; do [[ -n $f ]] && fail "$f" "tracked, must not be"; done
    problems=$((problems + 1))
  else
    say "no credential files tracked" "ok"
  fi
}

check_overrides() {
  head2 "Machine-local overrides (informational, never required)"
  local f
  for f in "$HOME/.zshrc.local" "$HOME/.gitconfig.local" "$HOME/.gitconfig-work"; do
    say "$(tilde "$f")" "$([[ -f $f ]] && echo present || echo absent)"
  done
}

# --- main -------------------------------------------------------------------
if [[ $MODE == check ]]; then
  echo "Checking this machine against $DOTFILES"
  check_links; check_packages; check_fonts; check_rex; check_nvim; check_secrets; check_overrides
  echo
  if [[ $problems -eq 0 ]]; then
    echo "In sync."
  else
    echo "$problems problem(s) found."
    exit 1
  fi
else
  [[ $MODE == dry ]] && echo "DRY RUN — nothing will be written"
  echo "Linking from $DOTFILES"
  for entry in "${TARGETS[@]}"; do link_one "${entry%%:*}" "${entry#*:}"; done
  echo
  echo "$linked linked, $skipped already correct, $backed_up backed up"
  check_overrides
fi
