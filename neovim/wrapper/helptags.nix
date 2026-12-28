{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      plugins = config.plugins.start ++ config.plugins.opt;
      pluginDocs = map (plugin: "${plugin.path}/doc") plugins;
    in
    {
      options.helpTags = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
        description = "Shared help index for plugins without prebuilt tags.";
      };

      config.helpTags = pkgs.runCommand "${config.name}-helptags" { } ''
        mkdir -p "$out/doc/plugins"

        for doc in ${lib.escapeShellArgs pluginDocs}; do
          if [[ -d "$doc" && ! -e "$doc/tags" ]]; then
            ln -s "$doc" "$out/doc/plugins/$(basename "$(dirname "$doc")")"
          fi
        done

        # E151 means there are no help files to index.
        ${config.package}/bin/nvim --headless -u NONE -i NONE \
          -c "try | helptags $out/doc | catch /:E151:/ | endtry" \
          -c 'if v:errmsg != "" | cquit | endif' \
          -c quit
      '';
    };
}
