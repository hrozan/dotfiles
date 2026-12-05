# Read by every zsh, interactive or not (and before zshrc.sh), so keep it to
# environment setup that non-interactive shells also need.

# Rust toolchain, installed by rustup into ~/.cargo (not by Homebrew).
# Guarded: without this test, every shell on a machine that has no rust yet
# starts with a "no such file or directory" error.
[[ -f $HOME/.cargo/env ]] && . "$HOME/.cargo/env"
