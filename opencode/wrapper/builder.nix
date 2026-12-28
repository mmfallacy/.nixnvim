{ config, ... }:
let
  inherit (config) wrapper;
in
{
  wrapper.builder =
    context@{ pkgs, config, ... }:
    let
      configTree = wrapper.config.build context;
      launcher = wrapper.launcher.build (context // { inherit configTree; });
    in
    pkgs.symlinkJoin {
      name = config.name;
      paths = [ launcher ] ++ wrapper.exposedPackages context;
      passthru = {
        config = configTree;
      };
      meta.mainProgram = config.name;
    };
}
