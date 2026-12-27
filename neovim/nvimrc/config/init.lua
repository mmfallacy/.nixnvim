vim.g.mapleader = ' '

require('lazy').setup({
  { 'stevearc/oil.nvim', cmd = 'Oil', opts = {} },
  { 'rest-nvim/rest.nvim', ft = 'http' },
}, {
  -- Resolve every spec from the immutable opt tree, never from Git.
  dev = { path = vim.env.NIXFORGE_NVIM_OPT, patterns = { '' }, fallback = false },
  install = { missing = false },
  change_detection = { enabled = false },
  performance = { reset_packpath = false, rtp = { reset = false } },
})
