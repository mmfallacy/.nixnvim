local opts = {
  dev = {
    -- Resolve every plugin from the wrapper's immutable opt tree.
    path = assert(vim.env.NIXNVIM_OPT, 'Run nvimrc through the Nix wrapper'),
    patterns = { '' },
    fallback = false,
  },

  performance = {
    reset_packpath = false,
    rtp = {
      reset = false,
    },
  },

  install = {
    missing = false,
  },
}

-- This contains the overrides for spec to make lazy.nvim work with nix.
local spec = {
  {
    'nvim-treesitter/nvim-treesitter',
    optional = true,
    opts = {
      ensure_installed = {},
    },
  },
  -- Configure mini.base16 since this standalone flake cannot rely on stylix
  {
    'echasnovski/mini.base16',
    opts = {
      palette = {
        base00 = '#1e1e2e', -- background
        base01 = '#313244', -- lighter bg
        base02 = '#45475a', -- selection bg
        base03 = '#585b70', -- comments, invisibles
        base04 = '#6c7086', -- dark foreground
        base05 = '#cdd6f4', -- default foreground
        base06 = '#f5e0dc', -- light foreground
        base07 = '#b4befe', -- lightest foreground
        base08 = '#f38ba8', -- red (errors)
        base09 = '#fab387', -- orange (warnings)
        base0A = '#f9e2af', -- yellow (annotations)
        base0B = '#a6e3a1', -- green (diff add)
        base0C = '#94e2d5', -- aqua (virtual text)
        base0D = '#89b4fa', -- blue (keywords, links)
        base0E = '#cba6f7', -- purple (functions)
        base0F = '#f2cdcd', -- pink (special, builtin)
      },
    },
  },
}

-- Set lazy.nvim up using custom wrapper
require('custom.lazy').setup(spec, opts)
