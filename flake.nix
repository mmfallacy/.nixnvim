{
  description = ".nixforge";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.xz";
    nixpkgs-master.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.xz";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    systems.url = "github:nix-systems/default";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    shared-lib = {
      url = "path:./shared-lib";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    neovim = {
      url = "path:./neovim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixpkgs-master.follows = "nixpkgs-master";
      inputs.nixpkgs-unstable.follows = "nixpkgs-unstable";
      inputs.systems.follows = "systems";
      inputs.flake-parts.follows = "flake-parts";
      inputs.shared-lib.follows = "shared-lib";
    };

    opencode = {
      url = "path:./opencode";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.systems.follows = "systems";
      inputs.flake-parts.follows = "flake-parts";
      inputs.shared-lib.follows = "shared-lib";
    };

    zellij = {
      url = "path:./zellij";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.systems.follows = "systems";
      inputs.flake-parts.follows = "flake-parts";
      inputs.shared-lib.follows = "shared-lib";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ ./options.nix ];
      systems = import inputs.systems;

      perSystem = { pkgs, ... }: {
        formatter = pkgs.nixfmt-tree;
      };

      flake = inputs.nixpkgs.lib.mkMerge [
        inputs.shared-lib.outputs
        {
          inherit (inputs.opencode) packages;
          opencode = builtins.removeAttrs inputs.opencode.outputs [ "packages" ];
        }
        {
          inherit (inputs.neovim) packages;
          neovim = builtins.removeAttrs inputs.neovim.outputs [ "packages" ];
        }
        {
          inherit (inputs.zellij) packages hjemModules;
          zellij = builtins.removeAttrs inputs.zellij.outputs [ "packages" ];
        }
      ];
    };
}
