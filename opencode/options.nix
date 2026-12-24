{ lib, ... }:
let
  inherit (lib) mkOption types;
  function = types.addCheck types.raw builtins.isFunction;
in
{
  options.flake.lib = mkOption {
    type = types.lazyAttrsOf types.raw;
    default = { };
  };

  options.flake.wrapper = {
    default = mkOption {
      type = function;
      description = "Build a wrapped OpenCode package from pkgs and one or more modules.";
    };

    builder = mkOption {
      type = function;
      description = "Package builder for pkgs.callPackage with an evaluated config.";
    };

    options = mkOption {
      type = types.deferredModule;
      description = "OpenCode option declarations for lib.evalModules.";
    };
  };
}
