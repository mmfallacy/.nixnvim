{ config, ... }:
let
  inherit (config) wrapper;
in
{
  flake.wrapper.builder =
    context@{ pkgs, ... }:
    let
      configTree = wrapper.config.build context;
      launcher = wrapper.launcher.build (context // { inherit configTree; });
    in
    pkgs.symlinkJoin {
      name = "opencode";
      paths = [ launcher ] ++ wrapper.exposedPackages context;
      passthru = { inherit configTree; };
      meta.mainProgram = "opencode";
    };
}
