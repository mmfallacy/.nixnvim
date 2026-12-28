{
  wrapper.module =
    { config, lib, ... }:
    {
      options.dev.enable = lib.mkEnableOption "loading Neovim configuration directly from a checkout";
      options.dev.configDir = lib.mkOption {
        type = lib.types.strMatching "/.*";
        description = "Absolute directory containing init.lua, read at startup in dev mode.";
      };

      config.env = lib.mkIf config.dev.enable {
        NIXNVIM_CONFIG = config.dev.configDir;
      };
    };
}
