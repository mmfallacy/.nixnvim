{ config, ... }:
let
  inherit (config) wrapper;
in
{
  wrapper.builder =
    pkgs: modules:
    let
      inherit (pkgs) lib;
      evaluated = lib.evalModules {
        specialArgs = { inherit pkgs; };
        modules = [ wrapper.module ] ++ lib.toList modules;
      };
      context = {
        inherit pkgs lib;
        inherit (evaluated) config;
      };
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
