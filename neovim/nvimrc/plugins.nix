{ pkgs, ... }:
{
  plugins = {
    start = [ pkgs.vimPlugins.lazy-nvim ];
    opt = [ pkgs.vimPlugins.oil-nvim ];
  };
}
