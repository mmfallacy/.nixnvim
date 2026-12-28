{ lib, ... }:
{
  wrapper.module =
    { lib, ... }:
    let
      inherit (lib) mkEnableOption mkOption types;
    in
    {
      options.dev.enable = mkEnableOption "OpenCode development mode using dev.configDir as XDG_CONFIG_HOME";
      options.dev.configDir = mkOption {
        type = types.strMatching "/.*";
        example = "/home/alice/work/config";
        description = ''
          Absolute XDG config root, required in dev mode. OpenCode reads its
          opencode/ subdirectory.
        '';
      };
    };

  wrapper.launcher.env =
    { config, ... }:
    lib.optionalAttrs config.dev.enable {
      XDG_CONFIG_HOME = config.dev.configDir;
    };
}
