{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.tuiSettings = lib.mkOption {
        type = lib.types.attrsOf (pkgs.formats.json { }).type;
        default = { };
        description = "OpenCode v2 terminal settings for cli.json.";
      };

      config.files."cli.json" = lib.mkIf (config.tuiSettings != { }) {
        generator = builtins.toJSON;
        value = config.tuiSettings;
      };
    };
}
