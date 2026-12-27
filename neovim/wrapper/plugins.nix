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
      install =
        group:
        lib.concatMapStringsSep "\n" (
          entry: "installPlugin ${lib.escapeShellArg "${entry.path}"} ${group}/${entry.name}"
        );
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
          pkgs.runCommand "${config.name}-plugins" { } ''
            mkdir -p "$out/pack/nixforge/"{start,opt}
            cd "$out/pack/nixforge"
            shopt -s dotglob nullglob

            installPlugin() {
              local src="$1" dest="$2"
              local docs=("$src"/doc/*.txt)
              if [[ -e "$src/doc/tags" || ''${#docs[@]} == 0 ]]; then
                ln -s "$src" "$dest"
                return
              fi

              # Only the new doc directory needs to be writable for :helptags.
              mkdir "$dest"
              ln -s -t "$dest" "$src"/*
              rm "$dest/doc"
              mkdir "$dest/doc"
              ln -s -t "$dest/doc" "$src"/doc/*
              (cd "$dest" && ${config.package}/bin/nvim --headless -u NONE -i NONE \
                -c 'helptags doc' -c 'if v:errmsg != "" | cquit | endif' -c quit)
            }

            ${install "start" start}
            ${install "opt" opt}
          '';

      config.wrapperArgs = [
        "--set"
        "NIXFORGE_NVIM_PACK"
        "${config.configTree}"
      ];
    };
}
