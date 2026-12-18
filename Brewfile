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
brew "leaf-markdown-viewer" # `leaf` Markdown viewer, configured by leaf/

# --- Languages / toolchains -------------------------------------------------
brew "nvm"                 # lazy-loaded in zshrc.sh
brew "node"
brew "cmake"
brew "clang-format"

# --- Containers -------------------------------------------------------------
brew "container"           # Apple container CLI, on PATH via zshrc.sh
brew "lazydocker"          # backs `lad`

# --- Casks ------------------------------------------------------------------
cask "kitty"                        # configured by kitty.conf
cask "ghostty"                      # configured by ghostty/config
cask "font-cascadia-code-nf"        # REQUIRED by kitty.conf's postscript_name pins
                                    # and by ghostty/config's font-family
cask "font-jetbrains-mono-nerd-font"
cask "docker-desktop"
cask "vlc"

# --- Language-manager packages ----------------------------------------------
cargo "nvim-mcp"
npm "markdownlint-cli"

