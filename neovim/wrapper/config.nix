{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption types;
    in
    {
      options = {
        configDir = mkOption {
          type = types.pathInStore;
          description = "Immutable Neovim configuration directory containing init.lua.";
        };
        configTree = mkOption {
          type = types.package;
          readOnly = true;
          description = "Assembled Neovim configuration, documentation, and packages.";
        };
        appName = mkOption {
          type = types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*";
          default = config.name;
          description = "Neovim's application name for config, data, state and cache directories.";
        };
      };

      config.configTree = pkgs.buildEnv {
        name = "${config.name}-config";
        paths = lib.optional (!config.dev.enable) config.configDir ++ [
          config.helpTags
          config.pluginTree
        ];
        postBuild = lib.optionalString (!config.dev.enable) ''
          if [[ ! -f "$out/init.lua" ]]; then
            echo "Neovim configDir must contain init.lua: ${config.configDir}" >&2
            exit 1
          fi
        '';
      };

      config.env = {
        NVIM_APPNAME = config.appName;
        NIXNVIM_CONFIG = lib.mkDefault "${config.configTree}";
        NIXNVIM_PACK = "${config.configTree}";
        VIMINIT = "source ${./bootstrap.lua}";
      };
    };
}
