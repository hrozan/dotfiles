#!/usr/bin/env bash
# Set up a fresh macOS machine from this repo. Safe to re-run.
#
#   git clone https://github.com/hrozan/dotfiles.git ~/.dotfiles
#   ~/.dotfiles/bootstrap.sh
#
# Steps: Homebrew -> packages (Brewfile) -> symlinks (install.sh)
#        -> neovim config -> zsh plugins.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
step() { printf '\n==> %s\n' "$1"; }

# --- 1. Homebrew ------------------------------------------------------------
step "Homebrew"
if command -v brew >/dev/null 2>&1; then
  echo "already installed: $(brew --prefix)"
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
# The installer adds this to ~/.zprofile; export it here so this script can
# keep going in the shell it is already running in.
for p in /opt/homebrew /usr/local; do
  [[ -x $p/bin/brew ]] && eval "$("$p/bin/brew" shellenv)" && break
done

# --- 2. Rust ----------------------------------------------------------------
# Must precede the Brewfile: its `cargo "..."` entries are installed with
# cargo, which rustup provides. rustup is not a Homebrew formula here -- it
# installs itself into ~/.cargo, which zshenv.sh puts on PATH.
step "Rust (rustup)"
if command -v cargo >/dev/null 2>&1; then
  echo "already installed: $(command -v cargo)"
else
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
  . "$HOME/.cargo/env"
fi

# --- 3. Packages ------------------------------------------------------------
step "Packages (Brewfile)"
brew bundle install --file="$DOTFILES/Brewfile"

# --- 4. Symlinks ------------------------------------------------------------
step "Symlinks"
"$DOTFILES/install.sh"

# --- 5. Neovim config (its own repo) ---------------------------------------
# Cloned over HTTPS so this works before an SSH key exists on the machine.
# Switch the remote to SSH afterwards if you want to push:
#   git -C ~/.config/nvim remote set-url origin git@github.com:hrozan/nvim.git
step "Neovim config"
if [[ -d $HOME/.config/nvim/.git ]]; then
  echo "already present: $HOME/.config/nvim"
else
  git clone https://github.com/hrozan/nvim.git "$HOME/.config/nvim"
fi

# --- 6. zsh plugins ---------------------------------------------------------
# zshrc.sh sources two files from an oh-my-zsh checkout (the `z` plugin and
# zsh-syntax-highlighting) but does not load the framework itself. Both are
# guarded by [[ -f ]], so a missing checkout degrades silently instead of
# erroring -- which is why it is worth installing them explicitly.
#
# KEEP_ZSHRC=yes is REQUIRED: without it the installer replaces ~/.zshrc and
# destroys the symlink install.sh just created.
step "zsh plugins"
if [[ -d $HOME/.oh-my-zsh ]]; then
  echo "already present: $HOME/.oh-my-zsh"
else
  RUNZSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

SYNTAX_DIR="$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
if [[ -d $SYNTAX_DIR ]]; then
  echo "already present: zsh-syntax-highlighting"
else
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$SYNTAX_DIR"
fi

# --- Done -------------------------------------------------------------------
cat <<'DONE'

==> Done. Remaining manual steps:
  - gh auth login                      (not stored in this repo: it holds a token)
  - open a new terminal, or: exec zsh
  - kitty: the Cascadia Code NF font came from the Brewfile; restart kitty
           if it was already running so it picks the font up
DONE
