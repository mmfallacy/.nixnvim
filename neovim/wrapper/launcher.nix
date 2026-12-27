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
        wrapperArgs = mkOption {
          type = types.listOf types.str;
          default = [ ];
        };
        finalPackage = mkOption {
          type = types.package;
          readOnly = true;
        };
      };

      config.finalPackage = pkgs.symlinkJoin {
        pname = name;
        version = package.version;
        paths = [ package ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          rm "$out/bin/nvim"
          makeWrapper ${package}/bin/nvim "$out/bin/${name}" ${lib.escapeShellArgs config.wrapperArgs}
          ${lib.optionalString (name != "nvim" || !pkgs.stdenv.hostPlatform.isLinux) ''
            rm -rf "$out/share/applications"
          ''}
        '';
        passthru = { inherit (config) configTree; };
        meta.mainProgram = name;
      };
    };
}
