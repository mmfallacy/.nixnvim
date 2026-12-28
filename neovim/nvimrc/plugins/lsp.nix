{ pkgs, ... }:
{
  plugins.opt = with pkgs.vimPlugins; [
    nvim-lspconfig
    lazydev-nvim
    conform-nvim
  ];
}
