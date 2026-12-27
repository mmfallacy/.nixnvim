{
  config,
  inputs,
  lib,
  ...
}:
{
  options.wrapper.module = lib.mkOption { type = lib.types.deferredModule; };

  config.flake.wrapper.build =
    pkgs: modules:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
      instance = pkgs.lib.evalModules {
        specialArgs = {
          inherit pkgs;
          pkgs-master = inputs.nixpkgs-master.legacyPackages.${system};
          pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
        };
        modules = [ config.wrapper.module ] ++ lib.toList modules;
      };
    in
    instance.config.finalPackage;
}
