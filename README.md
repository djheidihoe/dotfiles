# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

```sh
chezmoi init --apply djheidihoe
```

Managed so far: bash (`.bashrc`, `.bash_profile`, `.inputrc`), fzf preview, fish, nvim, `.gitconfig`.

`private_dot_config/http-status.md` is not applied to `$HOME`; it's fetched raw from `main` by the `ipcurl` function (bash and fish).

## Tools to install

The shell works without the nice-to-have tools: `.bashrc` checks for them and
skips or replaces what's missing.

| Tool | What it's for | Without it |
|---|---|---|
| **Needed** | | |
| chezmoi | installs and updates these dotfiles | |
| delta | colours for `git diff` and `git log` | git shows an error, `.gitconfig` uses it as pager |
| neovim | editor | falls back to vim, vi or nano |
| ripgrep, make, a C compiler | search and syntax colours in nvim | those parts of nvim don't work |
| **Nice to have** | | |
| starship | prompt | simple green prompt |
| fzf | `Ctrl-R` history search, `ff`, `eff`, `sff`, `cdf`, `nvf` | those don't work |
| bat | colours in `ff` previews and man pages | plain text |
| chafa | pictures in `ff` (Ghostty, kitty, ...) | shows the file type instead |
| lsd | `ls`, `ll`, `llt` with icons | normal `ls` |
| zoxide | `z name` jumps to a folder | no `z` |
| bash-completion | better Tab completion | basic completion |
| wl-clipboard | clipboard on Linux (Wayland): `pbpaste` | `pbpaste` needs xclip or xsel |
| **Only if you use them** | | |
| git-lfs | git repos with large files | those repos fail to check out |
| lazygit, lazydocker | `lg`, `ld` | |
| yt-dlp, wget, pandoc | `ytll`, `getmd`, `getmd2` | |

The icons in lsd, starship and nvim need a [Nerd Font](https://www.nerdfonts.com/) in the terminal.

Arch / Omarchy:

```sh
sudo pacman -S --needed chezmoi git-delta neovim ripgrep base-devel \
  starship fzf bat chafa lsd zoxide bash-completion wl-clipboard
```

macOS (its own bash is from 2007, so this installs a current one):

```sh
xcode-select --install
brew install bash chezmoi git-delta neovim ripgrep \
  starship fzf bat chafa lsd zoxide bash-completion@2
```

Windows (then use Git Bash; make and a C compiler are not included):

```sh
for id in twpayne.chezmoi dandavison.delta Neovim.Neovim BurntSushi.ripgrep.MSVC \
  Starship.Starship junegunn.fzf sharkdp.bat hpjansson.Chafa lsd-rs.lsd ajeetdsouza.zoxide; do
  winget install --exact --id "$id"
done
```

## Local secrets and paths

Keys and machine-specific paths don't belong in this repo. Put them in
`~/.config/fish/config.fish.ignored`. Bash and fish both load that file, and
chezmoi ignores it. Everything in it is optional: set only what the machine needs.

| Variable | Used by | If it's missing |
|---|---|---|
| `OPENAI_API_KEY` | nvim: ChatGPT.nvim | plugin doesn't load |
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
export OPENAI_API_KEY="your-key"
export privobs="$HOME/path/to/private-vault"
export workobs="$HOME/path/to/work-vault"
export privbew="$HOME/path/to/folder"
export workdir="$HOME/path/to/work"
```
