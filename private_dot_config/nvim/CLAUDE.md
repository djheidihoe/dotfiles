# Neovim config

- Format Lua with `stylua --search-parent-directories <file>`, never plain
  `stylua`: that misses the config and switches to tabs and double quotes.
  Style: single quotes, 2 spaces. If `stylua` isn't on the PATH, use Mason's:
  `~/.local/share/nvim/mason/bin/stylua` (Linux, macOS).
- Don't reformat code you aren't changing.
