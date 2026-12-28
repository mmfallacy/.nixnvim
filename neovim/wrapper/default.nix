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
      instance = pkgs.lib.evalModules {
        specialArgs = { inherit pkgs; };
        modules = [ config.wrapper.module ] ++ lib.toList modules;
      };
    in
    instance.config.finalPackage;
}
