{ pkgs, ... }:
{
  plugins.opt = with pkgs.vimPlugins; [
    telescope-nvim
    telescope-ui-select-nvim
    telescope-fzf-native-nvim
  ];
}
