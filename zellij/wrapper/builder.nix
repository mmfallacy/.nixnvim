{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      packageList = description: lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        inherit description;
      };

      packages = config.extraPackages ++ config.runtimePackages;
      pathArgs = lib.optionals (packages != [ ]) [
        "--prefix"
        "PATH"
        ":"
        (lib.makeBinPath packages)
      ];
    in
    {
      options = {
        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.zellij-unwrapped;
          description = "Zellij package to wrap.";
        };

        extraPackages = packageList "Packages exposed alongside Zellij and on its PATH.";
        runtimePackages = packageList "Packages added only to Zellij's PATH.";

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
        paths = [ config.package ] ++ config.extraPackages;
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
