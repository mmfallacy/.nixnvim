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

      # Most plugin packages already have the name their Lua loader expects.
      namedPlugin = types.submodule {
        options = {
          name = mkOption { type = types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*"; };
          path = mkOption { type = types.pathInStore; };
        };
      };
      plugin = types.coercedTo types.package (pkg: {
        name = lib.removePrefix "vimplugin-" (lib.getName pkg);
        path = pkg;
      }) namedPlugin;

      pluginList = mkOption {
        type = types.listOf plugin;
        default = [ ];
        description = "Plugin packages or explicit { name, path } entries.";
      };

      inherit (config.plugins) start opt;
      byName = lib.groupBy (entry: entry.name) (start ++ opt);
      duplicates = lib.filterAttrs (_: entries: builtins.length entries > 1) byName;
      links =
        group:
        map (entry: {
          name = "pack/nixforge/${group}/${entry.name}";
          inherit (entry) path;
        });
    in
    {
      options = {
        plugins.start = pluginList;
        plugins.opt = pluginList;
        configTree = mkOption {
          type = types.package;
          readOnly = true;
        };
      };

      config.configTree =
        if duplicates != { } then
          throw "Duplicate Neovim plugins: ${lib.concatStringsSep ", " (builtins.attrNames duplicates)}"
        else
          pkgs.linkFarm "${config.name}-plugins" (links "start" start ++ links "opt" opt);

      config.wrapperArgs = [
        "--set"
        "NIXFORGE_NVIM_PACK"
        "${config.configTree}"
      ];
    };
}
