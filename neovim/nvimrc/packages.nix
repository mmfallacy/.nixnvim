{ pkgs, ... }:
{
  runtimePackages = with pkgs; [
    lua-language-server
    stylua
    nil
    nixfmt

    curl
    fd
    ripgrep
  ];
}
