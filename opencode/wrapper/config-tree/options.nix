{
  flake.wrapper.options =
    { lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
      jsonObject = types.attrsOf (pkgs.formats.json { }).type;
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
    };
}
