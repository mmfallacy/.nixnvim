{ config, ... }:
let
  inherit (config.flake) wrapper;
in
{
  flake.wrapper.default =
    pkgs: modules:
    let
      evaluated = pkgs.lib.evalModules {
        specialArgs = { inherit pkgs; };
        modules = [ wrapper.options config.wrapper.module ] ++ pkgs.lib.toList modules;
      };
    in
    pkgs.callPackage wrapper.builder { inherit (evaluated) config; };

  flake.lib.wrap = wrapper.default;
}
