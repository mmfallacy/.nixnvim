{
  config,
  lib,
  ...
}:
{
  options.wrapper.module = lib.mkOption { type = lib.types.deferredModule; };

  config.flake.wrapper.build =
    pkgs: modules:
    let
      initial = pkgs.lib.evalModules {
        specialArgs = { inherit pkgs; };
        modules = [ config.wrapper.module ] ++ lib.toList modules;
      };

      build =
        {
          # List overridable options as function args.
          name,
          package,
          constants,
          extraPackages,
          runtimePackages,
        }@args:
        let
          instance = initial.extendModules {
            modules = [ { config = lib.mkForce args; } ];
          };
        in
        instance.config.finalPackage;
    in
    pkgs.lib.callPackageWith initial.config build { };
}
