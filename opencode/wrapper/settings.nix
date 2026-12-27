{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.settings = lib.mkOption {
        type = lib.types.attrsOf (pkgs.formats.json { }).type;
        default = { };
        description = "Server settings for opencode.json.";
      };

      config.files."opencode.json" = lib.mkIf (config.settings != { }) {
        generator = builtins.toJSON;
        value = config.settings;
      };
    };
}
