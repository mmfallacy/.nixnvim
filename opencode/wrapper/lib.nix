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
        modules = [ config.wrapper.module ] ++ pkgs.lib.toList modules;
      };
    in
    wrapper.builder {
      inherit pkgs;
      inherit (pkgs) lib;
      inherit (evaluated) config;
    };

  flake.lib.wrap = wrapper.default;
}
