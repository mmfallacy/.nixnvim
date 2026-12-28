{ pkgs, ... }:
{
  plugins.opt = with pkgs.vimPlugins; [
    onedarkpro-nvim
    night-owl-nvim
    mini-base16
    nvim-web-devicons
  ];
}
