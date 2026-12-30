# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

```sh
chezmoi init --apply djheidihoe
```

Managed so far: bash (`.bashrc`, `.bash_profile`), fish, nvim, `.gitconfig`.

`private_dot_config/http-status.md` is not applied to `$HOME`; it's fetched raw from `main` by the `ipcurl` function (bash and fish).
