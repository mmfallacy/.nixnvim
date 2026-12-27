{ config, ... }:
let
  inherit (config) wrapper;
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
      paths = [ launcher ] ++ wrapper.exposedPackages { inherit config; };
      passthru = { inherit configTree; };
      meta.mainProgram = "opencode";
    };
}
