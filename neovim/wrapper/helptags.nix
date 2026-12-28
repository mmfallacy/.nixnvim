{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.plugins) start opt;
      docPaths = builtins.listToAttrs (
        map (plugin: {
          name = plugin.name;
          value = "${plugin.path}/doc";
        }) (start ++ opt)
      );
    in
    {
      options.helpTags = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = "Shared help directory for plugins without a prebuilt tag index.";
      };

      config.helpTags =
        pkgs.runCommand "${config.name}-helptags"
          {
            __structuredAttrs = true;
            inherit docPaths;
          }
          ''
            mkdir -p "$out/doc/plugins"
            shopt -s nullglob

            # :helptags scans recursively, so plugins can share help filenames.
            for name in "''${!docPaths[@]}"; do
              doc="''${docPaths[$name]}"
              files=("$doc"/*.txt)
              if [[ ! -e "$doc/tags" && ''${#files[@]} -gt 0 ]]; then
                ln -s "$doc" "$out/doc/plugins/$name"
              fi
            done

            dirs=("$out"/doc/plugins/*)
            if (( ''${#dirs[@]} )); then
              ${config.package}/bin/nvim --headless -u NONE -i NONE \
                -c "helptags $out/doc" \
                -c 'if v:errmsg != "" | cquit | endif' \
                -c quit
            fi
          '';
    };
}
