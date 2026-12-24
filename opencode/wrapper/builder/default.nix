{ config, ... }:
let
  inherit (config.flake.wrapper) builder-parts;
in
{
  flake.wrapper.builder =
    {
      config,
      callPackage,
      symlinkJoin,
    }:
    let
      configTree = callPackage builder-parts.configTree { inherit config; };
      launcher = callPackage builder-parts.launcher { inherit config configTree; };
    in
    symlinkJoin {
      name = "opencode";
      paths = [ launcher ] ++ config.extraPackages;
      passthru = { inherit configTree; };
      meta.mainProgram = "opencode";
    };
}
