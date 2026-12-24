{ config, ... }:
let
  inherit (config.flake.wrapper) builder-parts;
in
{
  flake.wrapper.builder =
    { config, callPackage, symlinkJoin }:
    let
      configTree = callPackage builder-parts.configTree {
        inherit (config) settings tuiSettings;
      };
      launcher = callPackage builder-parts.launcher {
        inherit configTree;
        inherit (config) package extraEnv;
        pathPackages = config.extraPackages ++ config.runtimePackages;
      };
    in
    symlinkJoin {
      name = "opencode";
      paths = [ launcher ] ++ config.extraPackages;
      passthru = { inherit configTree; };
      meta.mainProgram = "opencode";
    };
}
