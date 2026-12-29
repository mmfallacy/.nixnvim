{
  description = ".nixforge zellij";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    systems.url = "github:nix-systems/default";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    shared-lib = {
      url = "path:../shared-lib";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    let
      inherit (inputs.shared-lib.lib) import-tree;
      inherit (inputs.nixpkgs) lib;
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;
      imports = lib.flatten [
        (import-tree ./wrapper)
      ];

      flake.hjemModules.zellij = import ./modules/hjem.nix { inherit (inputs.self) packages; };

      perSystem = { pkgs, ... }: {
        packages.zellijrc = inputs.self.wrapper.build pkgs (import-tree ./zellijrc);
      };
    };
}
