{ pkgs, extras, ... }:
let
  unstable = extras.pkgs-unstable.vimPlugins;
in
{
  plugins.opt = with pkgs.vimPlugins; [
    unstable.render-markdown-nvim
    unstable.live-preview-nvim
    typst-preview-nvim
    rest-nvim
  ];

  extraLuaPackages = ps: ps.rest-nvim.propagatedBuildInputs;
}
