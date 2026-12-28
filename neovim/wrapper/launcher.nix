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
      inherit (config) name package;
      envArgs = lib.concatLists (
        lib.mapAttrsToList (key: value: [
          "--set"
          key
          value
        ]) config.env
      );
    in
    {
      options = {
        name = mkOption {
          type = types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*";
          default = "nvim";
        };
        package = mkOption {
          type = types.package;
          default = pkgs.neovim-unwrapped;
          description = "Unwrapped Neovim package.";
        };
        env = mkOption {
          type = types.attrsOf types.str;
          default = { };
          internal = true;
        };
        wrapperArgs = mkOption {
          type = types.listOf types.str;
          default = [ ];
        };
        launcher = mkOption {
          type = types.package;
          internal = true;
          readOnly = true;
        };
      };

      config.launcher = pkgs.symlinkJoin {
        name = "${name}-launcher";
        paths = [ package ];
        nativeBuildInputs = [ pkgs.makeShellWrapper ];
        postBuild = ''
          # Keep the upstream runtime and man pages, but not its hard-coded launcher.
          rm -f "$out/share/applications/nvim.desktop"
          mv --update=none "$out/bin/nvim" "$out/bin/${name}"
          wrapProgramShell "$out/bin/${name}" \
            ${lib.escapeShellArgs (envArgs ++ config.wrapperArgs)}
        '';
      };
    };
}
