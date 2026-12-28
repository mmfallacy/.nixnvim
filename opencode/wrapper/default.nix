{ config, lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.wrapper = {
    module = mkOption { type = types.deferredModule; };
    builder = mkOption { type = types.raw; };
    exposedPackages = mkOption { type = types.functionTo (types.listOf types.package); };
    config = {
      build = mkOption { type = types.raw; };
      install = mkOption { type = types.functionTo types.lines; };
    };
    launcher = {
      build = mkOption { type = types.raw; };
      packages = mkOption { type = types.functionTo (types.listOf types.package); };
      env = mkOption { type = types.functionTo (types.attrsOf types.str); };
      args = mkOption { type = types.functionTo (types.listOf types.str); };
    };
  };

  config.flake.wrapper.build =
    pkgs: modules:
    pkgs.lib.makeOverridable (
      overrides:
      let
        instance = pkgs.lib.evalModules {
          specialArgs = { inherit pkgs; };
          modules = [
            config.wrapper.module
          ]
          ++ lib.toList modules
          ++ [
            { config = lib.mkForce overrides; }
          ];
        };
      in
      config.wrapper.builder {
        inherit pkgs;
        inherit (pkgs) lib;
        inherit (instance) config;
      }
    ) { };
}
