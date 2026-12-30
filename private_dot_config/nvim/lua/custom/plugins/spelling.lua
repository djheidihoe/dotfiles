-- Fixes common typos while typing. The word list is in spelling.vim, next to init.lua.
-- zn / zp rotate through spelling suggestions for the word under the cursor.
return {
  {
    'tpope/vim-abolish',
    event = 'VeryLazy',
    dependencies = { 'tweekmonster/spellrotate.vim' },
    config = function()
      vim.cmd.source(vim.fn.stdpath 'config' .. '/spelling.vim')
    end,
  },
}
