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
link zshenv.sh     "$HOME/.zshenv"
link .gitconfig    "$HOME/.gitconfig"
link .ideavimrc    "$HOME/.ideavimrc"
link kitty.conf    "$HOME/.config/kitty/kitty.conf"
link starship.toml "$HOME/.config/starship.toml"
link gh/config.yml "$HOME/.config/gh/config.yml"   # NOT hosts.yml: that holds a token
link claude/settings.json "$HOME/.claude/settings.json"

echo
echo "$linked linked, $skipped already correct, $backed_up backed up"

# Machine-specific settings live outside the repo, so a pull never conflicts
# between machines. zshrc.sh and .gitconfig already source these if present;
# git and zsh both ignore them silently when absent.
report_override() {
  local target="$1" example="$2" what="$3"
  if [[ -f $target ]]; then
    say "${target/#$HOME/~}" "present ($what)"
  else
    say "${target/#$HOME/~}" "absent  -> cp $example ${target/#$HOME/~}"
  fi
}

echo
echo "Machine-local overrides (not tracked in this repo):"
report_override "$HOME/.zshrc.local"    "$DOTFILES/zshrc.local.example"    "host-specific shell setup"
report_override "$HOME/.gitconfig.local" "$DOTFILES/gitconfig-work.example" "git identity for this machine"
report_override "$HOME/.gitconfig-work"  "$DOTFILES/gitconfig-work.example" "git identity inside work trees"
