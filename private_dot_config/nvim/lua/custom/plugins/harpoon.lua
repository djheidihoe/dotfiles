-- Harpoon: pin a few files and jump to them with one key. One list per folder
-- (the one nvim was started in), kept between sessions.
return {
  {
    'ThePrimeagen/harpoon',
    branch = 'harpoon2',
    lazy = false,
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      local harpoon = require 'harpoon'
      harpoon:setup {
        settings = {
          -- Keep deleted and reordered lines when the menu is closed, also
          -- without :w, and write them to disk right away
          save_on_toggle = true,
          sync_on_ui_close = true,
        },
      }

      vim.keymap.set('n', '<leader>a', function()
        harpoon:list():add()
        vim.notify('Harpoon: added ' .. vim.fn.expand '%:t')
      end, { desc = 'Harpoon: [a]dd file' })
      vim.keymap.set('n', '<C-e>', function()
        harpoon.ui:toggle_quick_menu(harpoon:list(), { border = 'rounded', title_pos = 'center' })
      end, { desc = 'Harpoon: menu' })

      for i, key in ipairs { '<C-s>', '<C-f>', '<C-g>' } do
        vim.keymap.set('n', key, function()
          harpoon:list():select(i)
        end, { desc = 'Harpoon: file ' .. i })
      end
    end,
  },
}
