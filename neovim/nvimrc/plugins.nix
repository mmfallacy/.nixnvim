{ pkgs, ... }:
{
  plugins = {
    start = [ pkgs.vimPlugins.lazy-nvim ];
    opt = with pkgs.vimPlugins; [
      oil-nvim
      rest-nvim
      plenary-nvim
      telescope-nvim
      telescope-fzf-native-nvim
    ];
  };

  extraLuaPackages = ps: ps.rest-nvim.propagatedBuildInputs;
}
