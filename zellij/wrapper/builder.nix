{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      pathArgs = lib.optionals (config.extraPackages != [ ]) [
        "--prefix"
        "PATH"
        ":"
        (lib.makeBinPath config.extraPackages)
      ];
    in
    {
      options = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.zellij-unwrapped;
          description = "Zellij package to wrap.";
        };

        extraPackages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Packages prepended to Zellij's PATH.";
        };

        name = lib.mkOption {
          type = lib.types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*";
          default = "zellij";
          description = "Name of the wrapped Zellij executable.";
        };

        finalPackage = lib.mkOption {
          type = lib.types.package;
          readOnly = true;
        };
      };

      config.finalPackage = pkgs.symlinkJoin {
        pname = config.name;
        version = config.package.version;
        paths = [ config.package ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          rm "$out/bin/zellij"
          makeWrapper "${config.package}/bin/zellij" "$out/bin/${config.name}" \
            --set ZELLIJ_CONFIG_DIR "${config.configTree}" ${lib.escapeShellArgs pathArgs}
        '';
        passthru.config = config.configTree;
        meta.mainProgram = config.name;
      };
    };
}
