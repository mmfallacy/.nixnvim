{
  flake.wrapper.builder-parts.launcher =
    {
      lib,
      makeWrapper,
      runCommand,
      configTree,
      package,
      extraEnv,
      pathPackages,
    }:
    let
      envArgs = lib.concatLists (lib.mapAttrsToList (key: value: [ "--set" key value ]) extraEnv);
    in
    runCommand "opencode-wrapped" { nativeBuildInputs = [ makeWrapper ]; } ''
      makeWrapper ${package}/bin/opencode "$out/bin/opencode" \
        --unset OPENCODE_CONFIG_DIR \
        --set XDG_CONFIG_HOME ${configTree} \
        --prefix PATH : ${lib.escapeShellArg (lib.makeBinPath pathPackages)} \
        ${lib.escapeShellArgs envArgs}
    '';
}
