# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/). Works on macOS, Linux and
Windows (Git Bash).

```sh
chezmoi init --apply djheidihoe
```

## What's in here

| File                                   | What it does                                                                                                       |
| ---                                    | ---                                                                                                                |
| `.profile`                             | login setup: Homebrew, Rust (cargo), Node (nvm), each only if installed                                            |
| `.bash_profile`, `.bashrc`, `.inputrc` | bash, the main shell                                                                                               |
| `.config/fish/config.fish`             | fish, the second shell; follows `.bashrc`                                                                          |
| `.config/starship.toml`                | prompt for both shells                                                                                             |
| `.config/fzf/fzf-preview.sh`           | previews for `ff` (text, pictures and PDFs)                                                                        |
| `.config/ghostty/config`               | only the `shell-integration-features` line (pictures in `ff` over ssh); the rest stays per machine; not on Windows |
| `.config/nvim`                         | editor (based on kickstart.nvim)                                                                                   |
| `.config/tmux/tmux.conf`               | tmux; no plugins, Catppuccin status line at the top (needs a Nerd Font)                                            |
| `.gitconfig`, `.config/git/ignore`     | git settings and the global ignore list                                                                            |
| `.chezmoiexternal.toml`                | nvim test setups, cloned on the first `chezmoi apply` (see below)                                                  |

`private_dot_config/http-status.md` is not applied to `$HOME`; it's fetched raw
from `main` by the `ipcurl` function (bash and fish).

When you change `.bashrc`, make the same change in `config.fish`.

## Tools to install

The shell works without the nice-to-have tools: `.bashrc` and `config.fish`
check for them and skip or replace what's missing.

| Tool                                        | What it's for                                         | Without it                                                         |
| ---                                         | ---                                                   | ---                                                                |
| **Needed**                                  |                                                       |                                                                    |
| chezmoi, git                                | install and update these dotfiles                     |                                                                    |
| delta                                       | colours for `git diff` and `git log`                  | plain git output (only set in `.gitconfig` if installed)           |
| neovim                                      | editor, installed or built per machine                | falls back to vim, vi or nano                                      |
| ripgrep, fd, zig (or make and a C compiler) | search and syntax colours in nvim                     | those parts of nvim don't work                                     |
| go, node, python                            | language servers in nvim: gopls; pyright, ts_ls; ruff | nvim skips those servers, installs them once the language is there |
| **Nice to have**                            |                                                       |                                                                    |
| starship                                    | prompt                                                | simple green prompt                                                |
| fzf                                         | `Ctrl-R` history search, `ff`, `eff`, `sff`, `cdf`    | those don't work                                                   |
| bat                                         | colours in `ff` previews and man pages                | plain text                                                         |
| chafa                                       | pictures in `ff` (Ghostty, kitty, ...)                | shows the file type instead                                        |
| poppler                                     | PDFs in `ff`: first page as a picture (with chafa)    | the text if there is `pdftotext` (Git Bash has it)                 |
| ripgrep-all                                 | `rga`: search in PDFs (with poppler), zip files, ...  | no `rga` (not in the Windows list)                                 |
| eza                                         | `ls`, `ll`, `llt`, `ltree` with icons and git status  | normal `ls`                                                        |
| zoxide                                      | `z name` jumps to a folder                            | no `z`                                                             |
| bash-completion                             | better Tab completion                                 | basic completion                                                   |
| wl-clipboard                                | clipboard on Linux (Wayland): `pbpaste`               | `pbpaste` needs xclip or xsel                                      |
| **Only if you use them**                    |                                                       |                                                                    |
| tmux                                        | terminal multiplexer                                  |                                                                    |
| git-lfs                                     | git repos with large files                            | those repos fail to check out                                      |
| yt-dlp, pandoc                              | `ytll`, `getmd`                                       |                                                                    |

The icons in eza, starship and nvim need a [Nerd Font](https://www.nerdfonts.com/) in the terminal.

`packages/` has a short list per OS: `Brewfile` (macOS), `arch.txt` (Arch /
Omarchy), `winget.txt` (Windows). Neovim, fish and languages aren't in them:
add those per machine.

## Pictures over ssh

`ff` shows real pictures over ssh if the other machine knows which terminal you
use. Set this up on the machine you connect **from**; chafa is needed on the other.

- **Ghostty**: nothing to do, `ssh-terminfo` is set by these dotfiles. After the
  first `chezmoi apply`, reload the config and open a new window.
- **Rex**: once per Mac `rex terminfo setup`, then once per host, with the name you
  use for ssh: `rex terminfo host install <host>`. Open a new terminal afterwards.

## New machine

**1. git and chezmoi**, the only things needed up front:

| OS             | How                                                                                                                                      |
| ---            | ---                                                                                                                                      |
| macOS          | `xcode-select --install` (git), then [Homebrew](https://brew.sh), then `brew install chezmoi`                                            |
| Arch / Omarchy | `sudo pacman -S --needed git chezmoi`                                                                                                    |
| Windows        | in PowerShell: `winget install -e --id Git.Git` and `winget install -e --id twpayne.chezmoi`, then open **Git Bash** for everything else |

**2. The dotfiles.** chezmoi asks once: *Work machine?* Answer `y` only on a
work computer. It then leaves `.gitconfig` and the global git ignore alone (IT,
SSO and the company's credential helper stay as they are) and skips fish.
The answer is kept in `~/.config/chezmoi/chezmoi.toml`; change it there.

```sh
chezmoi init --apply djheidihoe
```

Machines set up before the question existed: run `chezmoi init --promptDefaults`
once (answers no).

**3. The tools** from the list for this OS. Safe to run again:

```sh
bash "$(chezmoi source-path)/packages/install.sh"
```

On Windows each tool is tried for your user only first (no admin). Then run
`chezmoi apply` once more: `.gitconfig` only uses delta and gh once they're installed.

**4. Per OS:**

- macOS: the default shell is zsh, which these dotfiles don't cover. Make the
  current bash the login shell:
  ```sh
  echo "$(brew --prefix)/bin/bash" | sudo tee -a /etc/shells
  chsh -s "$(brew --prefix)/bin/bash"
  ```
  No admin (work Mac)? `chsh -s /bin/bash` uses the old bash 3.2, which works
  too, without `autocd` and `**`.
- Windows: start Git Bash as a login shell. In Windows Terminal the command is
  `bash.exe -l -i`; the Git Bash shortcut already does it.
- Windows: nvim reads `~/.config/nvim` when it's started from Git Bash. So it
  does the same when started from the Start menu or Explorer, set this once
  (PowerShell or cmd, no admin; applies to new windows):
  ```
  setx XDG_CONFIG_HOME "%USERPROFILE%\.config"
  ```
- Windows: nvim uses Git Bash for `:!`, `:r !` and `:terminal` (found next to
  `git.exe`; not with Scoop's Git).

## nvim test setups

`nvk`, `nvl` and `nvq` start nvim with another config (`NVIM_APPNAME`), to try
things without touching the main one:

| Shortcut | Folder                     | Comes from                                                                          |
| ---      | ---                        | ---                                                                                 |
| `nvk`    | `~/.config/nvim-kickstart` | [djheidihoe/kickstart.nvim](https://github.com/djheidihoe/kickstart.nvim)           |
| `nvl`    | `~/.config/nvim-lazy`      | [LazyVim/starter](https://github.com/LazyVim/starter)                               |
| `nvq`    | `~/.config/nvim-quarto`    | [jmbuhr/quarto-nvim-kickstarter](https://github.com/jmbuhr/quarto-nvim-kickstarter) |

chezmoi clones them on the first `chezmoi apply` and updates them with a
fast-forward pull. Local changes stay, unless the same lines changed upstream:
then the pull stops, and you commit or stash in that folder.

## Local secrets and paths

Keys and machine-specific paths don't belong in this repo. Put them in
`~/.config/fish/config.fish.ignored`. Bash and fish both load that file, and
chezmoi ignores it. Everything in it is optional: set only what the machine needs.

| Variable  | Used by                                  | If it's missing        |
| ---       | ---                                      | ---                    |
| `privobs` | nvim:  ("personal" vault), `privO`       | vault is skipped       |
| `workobs` | nvim:  ("work" vault), `workO`, `nvwork` | vault is skipped       |
| `privbew` | `privB`                                  | shortcut has no target |
| `workdir` | `workN`                                  | shortcut has no target |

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
