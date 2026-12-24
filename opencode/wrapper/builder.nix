{
  flake.wrapper.builder =
    {
      config,
      lib,
      formats,
      linkFarm,
      makeWrapper,
      runCommand,
      symlinkJoin,
    }:
    let
      json = formats.json { };
      configTree = linkFarm "opencode-config" {
        "opencode/opencode.json" = json.generate "opencode.json" config.settings;
        "opencode/cli.json" = json.generate "cli.json" config.tuiSettings;
      };

      packages = config.extraPackages ++ config.runtimePackages;
      envArgs = lib.concatLists (lib.mapAttrsToList (key: value: [ "--set" key value ]) config.extraEnv);

      wrapped = runCommand "opencode-wrapped" { nativeBuildInputs = [ makeWrapper ]; } ''
        makeWrapper ${config.package}/bin/opencode "$out/bin/opencode" \
          --unset OPENCODE_CONFIG_DIR \
          --set XDG_CONFIG_HOME ${configTree} \
          --prefix PATH : ${lib.escapeShellArg (lib.makeBinPath packages)} \
          ${lib.escapeShellArgs envArgs}
      '';
    in
    symlinkJoin {
      name = "opencode";
      paths = [ wrapped ] ++ config.extraPackages;
      passthru = { inherit configTree; };
      meta.mainProgram = "opencode";
    };
}
