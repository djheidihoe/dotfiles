return {
  {
    'folke/trouble.nvim',
    cmd = 'Trouble',
    opts = {},
    keys = {
      { '<leader>tt', '<cmd>Trouble diagnostics toggle<CR>', desc = '[T]oggle [T]rouble (list of errors and warnings)' },
      {
        ']t',
        function()
          require('trouble').next { mode = 'diagnostics', skip_groups = true, jump = true }
        end,
        desc = 'next trouble',
      },
      {
        '[t',
        function()
          require('trouble').prev { mode = 'diagnostics', skip_groups = true, jump = true }
        end,
        desc = 'previous trouble',
      },
    },
  },
}
