{
  flake.wrapper.options =
    { lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
      jsonObject = types.attrsOf (pkgs.formats.json { }).type;
      file = types.submodule {
        options.source = mkOption {
          type = types.nullOr types.path;
          default = null;
          description = "Source file or directory to copy into the config tree.";
        };
        options.text = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "Inline file contents, instead of a source path.";
        };
      };
    in
    {
      options.settings = mkOption {
        type = jsonObject;
        default = { };
        description = "Server settings for opencode.json.";
      };

      options.tuiSettings = mkOption {
        type = jsonObject;
        default = { };
        description = "OpenCode v2 terminal settings for cli.json.";
      };

      options.configDir = mkOption {
        type = types.nullOr types.path;
        default = null;
        description = "Base directory containing the contents of the OpenCode config directory.";
      };

      options.files = mkOption {
        type = types.attrsOf file;
        default = { };
        description = "Files overlaid on configDir, keyed by relative path. Set exactly one of source or text.";
      };
    };
}
