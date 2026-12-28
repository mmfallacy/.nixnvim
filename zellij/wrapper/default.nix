{
  config,
  lib,
  ...
}:
{
  options.wrapper.module = lib.mkOption { type = lib.types.deferredModule; };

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
      instance.config.finalPackage
    ) { };
}
