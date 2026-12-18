# Development environment setup

Setup notes for the configuration in
[hrozan/dotfiles](https://github.com/hrozan/dotfiles). The repo's
[README](https://github.com/hrozan/dotfiles#readme) is the reference for how
the configs are linked and synced; this page covers installing the tools they
depend on.

## macOS

The maintained path. Everything is scripted:

```bash
git clone https://github.com/hrozan/dotfiles.git ~/.dotfiles
~/.dotfiles/bootstrap.sh
```

That installs Homebrew, rustup, every package in the `Brewfile` (including the
Cascadia Code Nerd Font that `kitty.conf` requires), symlinks the configs,
clones the Neovim config, and installs the two zsh plugins.

Then sign in to GitHub, which is deliberately not stored in the repo, and start
a new shell:

```bash
gh auth login
exec zsh
```

To confirm a machine matches the repo afterwards:

```bash
~/.dotfiles/install.sh --check
```

## Linux (Manjaro)

> **Historical and unmaintained.** These were the original notes from a Manjaro
> machine. The configs have since moved to macOS and Homebrew, and
> `bootstrap.sh` does not support Linux. The package list below has drifted
> from what the configs now expect — `zshrc.sh` uses `lsd` rather than `exa`,
> for instance — so treat it as a starting point, not a recipe.

Install yay:

```bash
pamac install yay
```

Install tools:

```bash
yay -S kitty zsh zsh-completions starship fzf exa bat curlie z git-delta github-cli 1password chrome-gnome-shell
```

Log in to GitHub and clone the dotfiles:

```bash
gh auth login
gh repo clone dotfiles $HOME/.dotfiles
```

Install oh-my-zsh and the plugins:

```bash
sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" &&\
git clone https://github.com/unixorn/fzf-zsh-plugin.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/fzf-zsh-plugin &&\
git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting
```

Install node and tools:

```bash
yay -S nodejs npm nvm &&\
sudo npm install -g typescript typescript-language-server yaml-language-server bash-language-server vscode-langservers-extracted &&\
sudo npm install -g prettier
```

Install rust and tools:

```bash
yay -S rustup rust-analyzer &&\
rustup toolchain install stable
```

Install Lua and tools:

```bash
yay -S lua lua-language-server luarocks stylua
```

Install docker and tools:

```bash
yay -S docker docker-compose
```

```bash
sudo systemctl enable docker.service
sudo systemctl start docker.service
sudo gpasswd -a $USER docker
```
