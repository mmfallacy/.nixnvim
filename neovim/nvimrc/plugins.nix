{ pkgs, ... }:
{
  plugins = {
    start = [ pkgs.vimPlugins.lazy-nvim ];
    opt = with pkgs.vimPlugins; [
      oil-nvim
      rest-nvim
    ];
  };

  extraLuaPackages = ps: ps.rest-nvim.propagatedBuildInputs;
}
