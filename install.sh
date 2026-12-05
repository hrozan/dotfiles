#!/usr/bin/env bash
# Symlink this repo's config files into place.
#
#   ./install.sh              link everything (idempotent)
#   ./install.sh --dry-run    show what would change, touch nothing
#
# A real file already at the target is moved aside to <target>.bak.<timestamp>.
# A symlink already pointing at this repo is left alone.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
STAMP="$(date +%Y%m%d%H%M%S)"
linked=0 skipped=0 backed_up=0

[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=1
[[ "${1:-}" =~ ^(-h|--help)$ ]] && { sed -n '2,9p' "$0" | cut -c3-; exit 0; }

say() { printf '  %-34s %s\n' "$1" "$2"; }
run() { [[ $DRY_RUN -eq 1 ]] || "$@"; }

link() {
  local src="$DOTFILES/$1" target="$2" pretty="${2/#$HOME/~}"

  if [[ ! -e $src ]]; then
    say "$pretty" "SKIP (no $1 in repo)"; skipped=$((skipped + 1)); return
  fi

  if [[ -L $target ]]; then
    if [[ "$(readlink "$target")" == "$src" ]]; then
      say "$pretty" "ok"; skipped=$((skipped + 1)); return
    fi
    say "$pretty" "relink (was -> $(readlink "$target"))"
    run rm "$target"
  elif [[ -e $target ]]; then
    say "$pretty" "backup -> ${pretty}.bak.$STAMP"
    run mv "$target" "$target.bak.$STAMP"
    backed_up=$((backed_up + 1))
  else
    say "$pretty" "link"
  fi

  run mkdir -p "$(dirname "$target")"
  run ln -s "$src" "$target"
  linked=$((linked + 1))
}

[[ $DRY_RUN -eq 1 ]] && echo "DRY RUN — nothing will be written"
echo "Linking from $DOTFILES"

link zshrc.sh      "$HOME/.zshrc"
link .gitconfig    "$HOME/.gitconfig"
link .ideavimrc    "$HOME/.ideavimrc"
link kitty.conf    "$HOME/.config/kitty/kitty.conf"
link starship.toml "$HOME/.config/starship.toml"

echo
echo "$linked linked, $skipped already correct, $backed_up backed up"

# Machine-specific settings belong outside the repo, so a pull never conflicts:
#   ~/.zshrc.local       (not yet sourced — see Phase 2)
#   ~/.gitconfig-work    (not yet included — see Phase 2)
if [[ ! -f $HOME/.zshrc.local ]]; then
  echo "Note: no ~/.zshrc.local on this machine (for host-specific shell setup)."
fi
