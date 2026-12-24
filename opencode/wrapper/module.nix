{
  flake.wrapper.options =
    { lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
      jsonObject = types.attrsOf (pkgs.formats.json { }).type;
    in
    {
      options = {
        package = mkOption {
          type = types.package;
          default = pkgs.opencode;
        };

        extraPackages = mkOption {
          type = types.listOf types.package;
          default = [ ];
          description = "Packages exposed alongside OpenCode and on its PATH.";
        };

        runtimePackages = mkOption {
          type = types.listOf types.package;
          default = [ ];
          description = "Packages added only to OpenCode's PATH.";
        };

        extraEnv = mkOption {
          type = types.addCheck (types.attrsOf types.str) (
            env: lib.all (key: builtins.match "[A-Za-z_][A-Za-z0-9_]*" key != null) (builtins.attrNames env)
          );
          default = { };
        };

        wrapperArgs = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Additional makeWrapper arguments, applied after extraEnv.";
        };

        settings = mkOption {
          type = jsonObject;
          default = { };
          description = "Server settings for opencode.json.";
        };

        tuiSettings = mkOption {
          type = jsonObject;
          default = { };
          description = "OpenCode v2 terminal settings for cli.json.";
        };
      };
    };
}
