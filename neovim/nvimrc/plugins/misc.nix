{ pkgs, extras, ... }:
{
  plugins.opt = with pkgs.vimPlugins; [
    extras.mypkgs.oil-nvim
    snipe-nvim
    vim-sleuth
    flash-nvim
    lualine-nvim
  ];
}
