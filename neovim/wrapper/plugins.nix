{ inputs, ... }:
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
      inherit (inputs.shared-lib.lib) duplicate-keys-by;
      inherit (config) plugins;

      namedPlugin = types.submodule {
        options = {
          name = mkOption { type = types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*"; };
          path = mkOption { type = types.pathInStore; };
        };
      };

      pluginFromPackage = pkg: {
        name = lib.removePrefix "vimplugin-" (lib.getName pkg);
        path = pkg;
      };

      pluginType = types.coercedTo types.package pluginFromPackage namedPlugin;

      pluginList = mkOption {
        type = types.listOf pluginType;
        default = [ ];
        description = "Plugin packages or explicit { name, path } entries.";
      };

      duplicateNames = duplicate-keys-by (entry: entry.name) (plugins.start ++ plugins.opt);

      installPlugins =
        group:
        lib.concatMapStringsSep "\n" (
          plugin: "ln -s ${lib.escapeShellArg "${plugin.path}"} ${group}/${plugin.name}"
        ) plugins.${group};
    in
    {
      options = {
        plugins.start = pluginList;
        plugins.opt = pluginList;
        pluginTree = mkOption {
          type = types.package;
          readOnly = true;
          description = "Neovim packages under pack/nixforge/{start,opt}.";
        };
      };

      config.pluginTree =
        if duplicateNames != [ ] then
          throw "Duplicate Neovim plugins: ${lib.concatStringsSep ", " duplicateNames}"
        else
          pkgs.runCommand "${config.name}-plugins" { } ''
            mkdir -p "$out/pack/nixforge/"{start,opt}
            cd "$out/pack/nixforge"
            ${installPlugins "start"}
            ${installPlugins "opt"}
          '';
    };
}
