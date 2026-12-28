{ pkgs, extras, ... }:
let
  treesitter = extras.pkgs-unstable.vimPlugins.nvim-treesitter.withPlugins (
    parsers: with parsers; [
      bash
      c
      diff
      html
      javascript
      jsdoc
      json
      lua
      luadoc
      luap
      markdown
      markdown_inline
      printf
      python
      query
      regex
      toml
      tsx
      typescript
      vim
      vimdoc
      xml
      yaml
      zig
      nix
      http
      go
      gomod
      gosum
      svelte
    ]
  );
in
{
  plugins.opt = with pkgs.vimPlugins; [
    nvim-treesitter
    nvim-treesitter-context
  ];

  # Make parsers and queries discoverable without loading nvim-treesitter.
  plugins.start = [
    (pkgs.symlinkJoin {
      name = "treesitter-grammars";
      paths = treesitter.dependencies;
    })
  ];
}
