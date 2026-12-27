{ pkgs, ... }:
let
  treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (parsers: [
    parsers.nix
    parsers.http
  ]);
in
{
  # Make parsers and queries discoverable without loading nvim-treesitter.
  plugins.start = [
    (pkgs.symlinkJoin {
      name = "treesitter-grammars";
      paths = treesitter.dependencies;
    })
  ];
}
