{
  description = ".nixforge shared library";

  inputs.nixpkgs-lib.url = "github:nix-community/nixpkgs.lib";

  outputs =
    inputs:
    let
      inherit (inputs.nixpkgs-lib) lib;
    in
    {
      lib.import-tree = import ./import-tree.nix { inherit lib; };
    };
}
