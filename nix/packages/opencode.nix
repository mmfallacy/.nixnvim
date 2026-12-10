{
  opencode,
  claude-code,
  worktrunk,
  stdenvNoCC,
  runCommand,
  symlinkJoin,
  makeWrapper,
  lib,
  wrapperArgs ? [ ],
  # Mock XDG_CONFIG_HOME to allow opencode to use ../../opencode as global overridable configuration.
  xdgConfig ? "${placeholder "out"}/share",
  runtimeDeps ? [ ],
}:
let
  worktrunk-plugin = runCommand "worktrunk-opencode-plugin-${worktrunk.version}" { } ''
    install -Dm444 ${worktrunk.src}/dev/opencode-plugin.ts $out/index.ts
    install -Dm444 ${worktrunk.src}/LICENSE $out/LICENSE
  '';

  opencode-wrapped = stdenvNoCC.mkDerivation {
    name = "opencode-wrapped";
    buildInputs = [ makeWrapper ];

    src = ../../opencode;

    installPhase = ''
      runHook preInstall

      mkdir -p $out/bin
      mkdir -p $out/share

      cp -r $src $out/share/

      makeWrapper ${opencode}/bin/opencode $out/bin/opencode \
        --set XDG_CONFIG_HOME "${xdgConfig}" \
        --set OPENCODE_DISABLE_LSP_DOWNLOAD true \
        --set OPENCODE_EXPERIMENTAL_LSP_TOOL true \
        --set OPENCODE_WORKTRUNK_PLUGIN "${worktrunk-plugin}" \
        --set-default WORKTRUNK_CONFIG_PATH "${xdgConfig}/opencode/worktrunk.toml" \
        --prefix PATH : ${lib.makeBinPath runtimeDeps}
        ${lib.escapeShellArgs wrapperArgs}

      runHook postInstall
    '';

    dontCheckForBrokenSymlinks = true;
  };
in
symlinkJoin {
  name = "opencode";

  paths = [
    opencode-wrapped
    # for claude-specific models
    claude-code
  ]
  ++ runtimeDeps;
}
