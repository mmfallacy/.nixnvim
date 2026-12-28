{ pkgs, ... }:
{
  plugins.opt = with pkgs.vimPlugins; [
    mini-ai
    mini-cursorword
    mini-files
    mini-hipatterns
    mini-pairs
    mini-splitjoin
    mini-statusline
    mini-surround
  ];
}
