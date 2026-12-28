{ pkgs, extras, ... }:
let
  unstable = extras.pkgs-unstable.vimPlugins;
in
{
  plugins.opt = with pkgs.vimPlugins; [
    unstable.headhunter-nvim
    unstable.neogit
    diffview-nvim
    gitsigns-nvim
    octo-nvim
  ];
}
