# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

```sh
chezmoi init --apply djheidihoe
```

Managed so far: bash (`.bashrc`, `.bash_profile`), fish, nvim, `.gitconfig`.

`private_dot_config/http-status.md` is not applied to `$HOME`; it's fetched raw from `main` by the `ipcurl` function (bash and fish).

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
