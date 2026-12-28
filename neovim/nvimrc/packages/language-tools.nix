{ pkgs, extras, ... }:
{
  runtimePackages = with pkgs; [
    # Lua
    lua-language-server
    stylua

    # Nix
    nil
    nixd
    alejandra
    extras.pkgs-unstable.nixfmt

    # Markdown and prose
    marksman
    extras.pkgs-unstable.harper

    # Bash
    bash-language-server
    shellcheck
    shfmt

    # JavaScript, TypeScript, HTML, CSS and JSON
    vscode-langservers-extracted
    prettier

    # JSON
    jq
  ];
}
