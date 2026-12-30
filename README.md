# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

```sh
chezmoi init --apply djheidihoe
```

Managed so far: fish, nvim, `.gitconfig`, `.bashrc`.

`private_dot_config/http-status.md` is not applied to `$HOME`; it's fetched raw by the fish `ipcurl` function.
