{
  description = ".nixforge shared library";

  inputs.nixpkgs-lib.url = "github:nix-community/nixpkgs.lib";

  outputs =
    inputs:
    let
      inherit (inputs.nixpkgs-lib) lib;
    in
    {
      lib.duplicate-keys-by = import ./duplicate-keys-by.nix { inherit lib; };
      lib.import-tree = import ./import-tree.nix { inherit lib; };
      lib.kdl = import ./kdl.nix { inherit lib; };
    };
}
