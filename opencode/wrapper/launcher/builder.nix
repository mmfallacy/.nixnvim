{ config, ... }:
let
  inherit (config) wrapper;
in
{
  flake.wrapper.builder-parts.launcher =
    {
      config,
      configTree,
      lib,
      makeWrapper,
      stdenvNoCC,
    }:
    let
      inherit (config) package extraEnv wrapperArgs;
      pathPackages = wrapper.launcher.packages { inherit config lib; };
      envArgs = lib.concatLists (
        lib.mapAttrsToList (key: value: [
          "--set"
          key
          value
        ]) extraEnv
      );
    in
    stdenvNoCC.mkDerivation (finalAttrs: {
      name = "opencode-wrapped";
      dontUnpack = true;
      nativeBuildInputs = [ makeWrapper ];
      inherit wrapperArgs;

      installPhase = ''
        runHook preInstall

        mkdir -p "$out/bin"

        makeWrapper ${package}/bin/opencode "$out/bin/opencode" \
          --unset OPENCODE_CONFIG_DIR \
          --set XDG_CONFIG_HOME ${configTree} \
          --prefix PATH : ${lib.escapeShellArg (lib.makeBinPath pathPackages)} \
          ${lib.escapeShellArgs (envArgs ++ finalAttrs.wrapperArgs)}

        runHook postInstall
      '';
    });
}
