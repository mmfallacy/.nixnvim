vim.g.mapleader = ' '

require('lazy').setup({
  { 'stevearc/oil.nvim', cmd = 'Oil', opts = {} },
  { 'rest-nvim/rest.nvim', ft = 'http' },
  {
    'nvim-telescope/telescope.nvim',
    cmd = 'Telescope',
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-telescope/telescope-fzf-native.nvim' },
    config = function()
      local telescope = require('telescope')
      telescope.setup({})
      telescope.load_extension('fzf')
    end,
  },
}, {
  -- Resolve every spec from the immutable opt tree, never from Git.
  dev = { path = vim.env.NIXFORGE_NVIM_OPT, patterns = { '' }, fallback = false },
  install = { missing = false },
  change_detection = { enabled = false },
  performance = { reset_packpath = false, rtp = { reset = false } },
})
