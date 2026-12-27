{
  wrapper.module =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options = {
        configDir = mkOption {
          type = types.addCheck types.pathInStore (dir: builtins.pathExists "${dir}/init.lua");
          description = "Immutable Neovim configuration directory containing init.lua.";
        };
        appName = mkOption {
          type = types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*";
          default = config.name;
          description = "Neovim's application name for config, data, state and cache directories.";
        };
      };

      config.wrapperArgs = [
        "--set"
        "NVIM_APPNAME"
        config.appName
        "--set"
        "NIXFORGE_NVIM_CONFIG"
        "${config.configDir}"
        "--set"
        "VIMINIT"
        "source ${./bootstrap.lua}"
      ];
    };
}
