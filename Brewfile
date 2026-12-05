# Package manifest for this machine. Restore with:
#   brew bundle install --file=Brewfile
# Refresh after installing something new with:
#   brew bundle dump --force --file=Brewfile   (then re-prune, see bottom)

tap "anomalyco/tap"

# --- Shell / prompt ---------------------------------------------------------
brew "starship"            # prompt, configured by starship.toml
brew "fzf"                 # Ctrl-R / Ctrl-T / Alt-C integration in zshrc.sh
brew "lsd"                 # backs the `l` / `la` aliases
brew "eza"                 # alternative ls; kept, not currently aliased
brew "bat"                 # backs the `cat` alias

# --- Git --------------------------------------------------------------------
brew "gh"
brew "lazygit"             # backs `g s` / `lg`
brew "git-delta"           # required by .gitconfig (pager + diffFilter)

# --- Editor -----------------------------------------------------------------
brew "neovim"              # config lives in github.com/hrozan/nvim

# --- Languages / toolchains -------------------------------------------------
brew "nvm"                 # lazy-loaded in zshrc.sh
brew "node"
brew "pyenv"               # initialised in zshrc.sh
brew "pyenv-virtualenv"
brew "pipx"
brew "jupyterlab"
brew "cmake"
brew "clang-format"

# --- Containers -------------------------------------------------------------
brew "container"           # Apple container CLI, on PATH via zshrc.sh
brew "lazydocker"          # backs `lad`

# --- macOS utilities --------------------------------------------------------
brew "duti"                # default-app associations

# --- Libraries (explicit so a fresh install matches this machine) -----------
brew "openssl@3", link: true
brew "readline"
brew "sqlite"
brew "xz"
brew "zlib"

# --- Casks ------------------------------------------------------------------
cask "kitty"                        # configured by kitty.conf
cask "font-cascadia-code-nf"        # REQUIRED by kitty.conf's postscript_name pins
cask "font-jetbrains-mono-nerd-font"
cask "docker-desktop"
cask "visual-studio-code"
cask "vlc"

# --- Language-manager packages ----------------------------------------------
cargo "create-tauri-app"
cargo "nvim-mcp"
npm "markdownlint-cli"

# Deliberately NOT tracked here: btop, ghostty, zed.
# `brew bundle dump --force` will re-add them if they are installed locally;
# remove them again before committing.
