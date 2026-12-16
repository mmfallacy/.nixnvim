{
  opencode,
  stdenvNoCC,
  runCommand,
  symlinkJoin,
  makeWrapper,
  lib,
  wrapperArgs ? [ ],
  # Mock XDG_CONFIG_HOME to allow opencode to use ../../opencode as global overridable configuration.
  xdgConfig ? "${placeholder "out"}/share",
  runtimeDeps ? [ ],
  vendoredPlugins ? [ ],
}:
let
  opencode-wrapped = stdenvNoCC.mkDerivation (finalAttrs: {
    name = "opencode-wrapped";
    inherit wrapperArgs;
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
        --prefix PATH : ${lib.makeBinPath runtimeDeps} \
        ${lib.escapeShellArgs finalAttrs.wrapperArgs}

      runHook postInstall
    '';

    dontCheckForBrokenSymlinks = true;
  });

  # copy instead of symlink as opencode fails to discover
  plugins = runCommand "opencode-plugins" { paths = lib.flatten vendoredPlugins; } ''
    mkdir -p "$out/opencode/plugins"
    for plugin in $paths; do
      cp --recursive --dereference "$plugin/." "$out/"
    done
  '';

  opencode-wired = opencode-wrapped.overrideAttrs (old: {
    wrapperArgs = lib.flatten [
      old.wrapperArgs
      "--set"
      "OPENCODE_VENDORED_PLUGINS"
      "${plugins}/opencode/plugins"
    ];
  });

in
symlinkJoin {
  name = "opencode";

  paths = lib.flatten [
    opencode-wired
    runtimeDeps
    plugins
  ];
}
