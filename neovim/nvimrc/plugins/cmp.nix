{ pkgs, ... }:
{
  plugins.opt = with pkgs.vimPlugins; [
    nvim-cmp
    cmp-nvim-lsp
    cmp-buffer
    cmp-path
    cmp-emoji
    cmp_luasnip

    blink-cmp
    blink-emoji-nvim
    blink-cmp-avante

    friendly-snippets
    luasnip
  ];
}
