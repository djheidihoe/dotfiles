# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). Works on macOS, Linux and
Windows (Git Bash).

```sh
chezmoi init --apply djheidihoe
```

## What's in here

| File | What it does |
|---|---|
| `.profile` | login setup: Homebrew, Rust (cargo), Node (nvm), each only if installed |
| `.bash_profile`, `.bashrc`, `.inputrc` | bash, the main shell |
| `.config/fish/config.fish` | fish, the second shell; follows `.bashrc` |
| `.config/starship.toml` | prompt for both shells |
| `.config/fzf/fzf-preview.sh` | previews for `ff` (text and pictures) |
| `.config/nvim` | editor (based on kickstart.nvim) |
| `.config/tmux/tmux.conf` | tmux; fetches its plugins (TPM) the first time it starts |
| `.gitconfig`, `.config/git/ignore` | git settings and the global ignore list |
| `.chezmoiexternal.toml` | nvim test setups, cloned on the first `chezmoi apply` (see below) |

`private_dot_config/http-status.md` is not applied to `$HOME`; it's fetched raw
from `main` by the `ipcurl` function (bash and fish).

When you change `.bashrc`, make the same change in `config.fish`.

## Tools to install

The shell works without the nice-to-have tools: `.bashrc` and `config.fish`
check for them and skip or replace what's missing.

| Tool | What it's for | Without it |
|---|---|---|
| **Needed** | | |
| chezmoi, git | install and update these dotfiles | |
| delta | colours for `git diff` and `git log` | git shows an error, `.gitconfig` uses it as pager |
| neovim | editor | falls back to vim, vi or nano |
| ripgrep, make, a C compiler | search and syntax colours in nvim | those parts of nvim don't work |
| **Nice to have** | | |
| starship | prompt | simple green prompt |
| fzf | `Ctrl-R` history search, `ff`, `eff`, `sff`, `cdf` | those don't work |
| bat | colours in `ff` previews and man pages | plain text |
| chafa | pictures in `ff` (Ghostty, kitty, ...) | shows the file type instead |
| eza | `ls`, `ll`, `llt`, `ltree` with icons and git status | normal `ls` |
| zoxide | `z name` jumps to a folder | no `z` |
| bash-completion | better Tab completion | basic completion |
| wl-clipboard | clipboard on Linux (Wayland): `pbpaste` | `pbpaste` needs xclip or xsel |
| **Only if you use them** | | |
| tmux | terminal multiplexer | |
| git-lfs | git repos with large files | those repos fail to check out |
| yt-dlp, pandoc | `ytll`, `getmd` | |

The icons in eza, starship and nvim need a [Nerd Font](https://www.nerdfonts.com/) in the terminal.

Arch / Omarchy:

```sh
sudo pacman -S --needed chezmoi git git-delta neovim ripgrep base-devel \
  starship fzf bat chafa eza zoxide bash-completion wl-clipboard
```

macOS (its own bash is from 2007, so this installs a current one and makes it
the login shell):

```sh
xcode-select --install
brew install bash chezmoi git-delta neovim ripgrep \
  starship fzf bat chafa eza zoxide bash-completion@2
echo "$(brew --prefix)/bin/bash" | sudo tee -a /etc/shells
chsh -s "$(brew --prefix)/bin/bash"
```

Windows (then use Git Bash; make and a C compiler are not included):

```sh
for id in twpayne.chezmoi Git.Git dandavison.delta Neovim.Neovim BurntSushi.ripgrep.MSVC \
  Starship.Starship junegunn.fzf sharkdp.bat hpjansson.Chafa eza-community.eza ajeetdsouza.zoxide; do
  winget install --exact --id "$id"
done
```

## nvim test setups

`nvk`, `nvl` and `nvq` start nvim with another config (`NVIM_APPNAME`), to try
things without touching the main one:

| Shortcut | Folder | Comes from |
|---|---|---|
| `nvk` | `~/.config/nvim-kickstart` | [djheidihoe/kickstart.nvim](https://github.com/djheidihoe/kickstart.nvim) |
| `nvl` | `~/.config/nvim-lazy` | [LazyVim/starter](https://github.com/LazyVim/starter) |
| `nvq` | `~/.config/nvim-quarto` | [jmbuhr/quarto-nvim-kickstarter](https://github.com/jmbuhr/quarto-nvim-kickstarter) |

chezmoi clones them on the first `chezmoi apply` and updates them with a
fast-forward pull. Local changes stay, unless the same lines changed upstream:
then the pull stops, and you commit or stash in that folder.

## Local secrets and paths

Keys and machine-specific paths don't belong in this repo. Put them in
`~/.config/fish/config.fish.ignored`. Bash and fish both load that file, and
chezmoi ignores it. Everything in it is optional: set only what the machine needs.

| Variable | Used by | If it's missing |
|---|---|---|
| `privobs` | nvim: obsidian.nvim ("personal" vault), `privO` | vault is skipped |
| `workobs` | nvim: obsidian.nvim ("work" vault), `workO`, `nvwork` | vault is skipped |
| `privbew` | `privB` | shortcut has no target |
| `workdir` | `workN` | shortcut has no target |

To set up a new machine, create the file and make it readable only by you:

```sh
touch ~/.config/fish/config.fish.ignored
chmod 600 ~/.config/fish/config.fish.ignored
```

Then add the lines you need. Keep to plain `export NAME="value"`, which works in
both shells; without `export`, nvim can't see the value.

```sh
export privobs="$HOME/path/to/private-vault"
export workobs="$HOME/path/to/work-vault"
export privbew="$HOME/path/to/folder"
export workdir="$HOME/path/to/work"
```
