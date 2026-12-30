return {
  {
    'jackMort/ChatGPT.nvim',
    -- Only load when an API key is set, otherwise it warns on every start
    cond = function()
      return (vim.env.OPENAI_API_KEY or '') ~= ''
    end,
    event = 'VeryLazy',
    config = function()
      require('chatgpt').setup()
    end,
    dependencies = {
      'MunifTanjim/nui.nvim',
      'nvim-lua/plenary.nvim',
      'folke/trouble.nvim',
      'nvim-telescope/telescope.nvim',
    },
  },
}
