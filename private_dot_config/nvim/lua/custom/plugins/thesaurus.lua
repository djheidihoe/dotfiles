-- Word lookup with :Telescope thesaurus lookup. Datamuse needs no API key.
return {
  {
    'rafi/telescope-thesaurus.nvim',
    init = function()
      vim.g.thesaurus = { provider = 'datamuse' }
    end,
  },
}
