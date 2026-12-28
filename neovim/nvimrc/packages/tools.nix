{ pkgs, ... }:
{
  runtimePackages = with pkgs; [
    curl
    fd
    ripgrep
    websocat
    lsof
    gh
    tree-sitter
  ];
}
