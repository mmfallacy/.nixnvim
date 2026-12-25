{
  flake.wrapper.options =
    { lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.runtimePackages = mkOption {
        type = types.listOf types.package;
        default = [ ];
        description = "Packages added only to OpenCode's PATH.";
      };

      options.extraEnv = mkOption {
        type = types.addCheck (types.attrsOf types.str) (
          env: lib.all (key: builtins.match "[A-Za-z_][A-Za-z0-9_]*" key != null) (builtins.attrNames env)
        );
        default = { };
      };

      options.wrapperArgs = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Additional makeWrapper arguments, applied after extraEnv.";
      };
    };
}
