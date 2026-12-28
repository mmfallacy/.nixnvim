{
  description = ".nixforge opencode";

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

      perSystem = { config, pkgs, ... }: {
        packages.shilpa = inputs.self.wrapper.build pkgs (import-tree ./shilpa);
        packages.shilpa-dev = inputs.self.wrapper.build pkgs {
          imports = import-tree ./shilpa;
          name = lib.mkForce "shilpa-dev";
          dev = {
            enable = true;
            configDir = "/home/mmfallacy/.nixnvim-new/opencode-dev";
          };
        };
        packages.export-config = pkgs.callPackage ./export-config.nix {
          source = config.packages.shilpa.config;
        };
      };
    };
}
