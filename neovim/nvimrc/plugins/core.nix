{ pkgs, ... }:
{
  plugins.start = [ pkgs.vimPlugins.lazy-nvim ];
  plugins.opt = with pkgs.vimPlugins; [
    plenary-nvim
    nui-nvim
    snacks-nvim
  ];
}
