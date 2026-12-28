{
  description = ".nixforge neovim";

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

      perSystem =
        {
          config,
          extras,
          pkgs,
          system,
          ...
        }:
        let
          default = {
            inherit system;
            config.allowUnfree = true;
          };
        in
        {
          _module.args.pkgs = import inputs.nixpkgs default;

          _module.args.extras = rec {
            pkgs-unstable = import inputs.nixpkgs-unstable default;
            pkgs-master = import inputs.nixpkgs-master default;
            mypkgs = pkgs-unstable.callPackage ./packages { };
          };

          packages.nvimrc = inputs.self.wrapper.build pkgs {
            imports = import-tree ./nvimrc;
            _module.args = { inherit extras; };
          };
          packages.nvimrc-dev = config.packages.nvimrc.override {
            name = "nvim-dev";
            appName = "nvim-dev";
            dev = {
              enable = true;
              configDir = "/home/mmfallacy/.nixnvim-new/neovim/nvimrc/config";
            };
          };
        };
    };
}
