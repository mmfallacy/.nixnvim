{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.xz";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    systems.url = "github:nix-systems/default";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    let
      inherit (inputs.nixpkgs) lib;
      isNonPrefixed = file: file.hasExt "nix" && !(lib.hasPrefix "_" file.name);
      isAnyPathPrefixed =
        root: path:
        lib.all (component: !(lib.hasPrefix "_" component)) (
          lib.splitString "/" (lib.removePrefix "${toString root}/" (toString path))
        );
      import-tree =
        path:
        lib.pipe path [
          (lib.fileset.fileFilter isNonPrefixed)
          (lib.fileset.toList)
          (builtins.filter (isAnyPathPrefixed path))
        ];
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      imports = lib.flatten [
        (import-tree ./packages)
      ];

      perSystem =
        { system, ... }:
        let
          default = {
            inherit system;
            config.allowUnfree = true;
          };
          pkgs = import inputs.nixpkgs default;
        in
        {
          _module.args.pkgs = pkgs;
          _module.args.extras = {
            pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
          };
        };
    };
}
