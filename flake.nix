{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.05/nixexprs.tar.xz";
    nixpkgs-unstable.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";
    systems.url = "github:nix-systems/default";
    adios-flake.url = "github:Mic92/adios-flake";
  };

  outputs =
    inputs@{ self, adios-flake, ... }:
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
    adios-flake.lib.mkFlake {
      inherit inputs self;
      systems = import inputs.systems;

      modules = lib.flatten [
        (import-tree ./packages)
      ];
    };
}
