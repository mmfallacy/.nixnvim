{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.zellij;
          description = "Zellij package to wrap.";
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
            --set ZELLIJ_CONFIG_DIR "${config.configTree}"
        '';
        passthru.config = config.configTree;
        meta.mainProgram = config.name;
      };
    };
}
