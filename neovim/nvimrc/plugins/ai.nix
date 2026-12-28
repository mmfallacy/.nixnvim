{ pkgs, extras, ... }:
{
  plugins.opt = [
    extras.mypkgs."99-nvim"
    pkgs.vimPlugins.supermaven-nvim
  ];
}
