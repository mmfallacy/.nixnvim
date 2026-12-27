{
  wrapper.module =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
      plugin = types.submodule {
        options.source = mkOption {
          type = types.path;
          description = "Local plugin directory including its JavaScript dependencies.";
        };
        options.runtimePackages = mkOption {
          type = types.listOf types.package;
          default = [ ];
          description = "Executables required by this plugin.";
        };
      };
    in
    {
      options.plugins = mkOption {
        type = types.attrsOf plugin;
        default = { };
        description = "Local plugins installed under plugins/<name>.";
      };
      config.files = lib.mapAttrs' (
        name: plugin: lib.nameValuePair "plugins/${name}" { inherit (plugin) source; }
      ) config.plugins;
    };

  wrapper.launcher.packages =
    { config, lib, ... }:
    lib.concatMap (plugin: plugin.runtimePackages) (lib.attrValues config.plugins);
}
