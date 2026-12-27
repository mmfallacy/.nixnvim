{ config, ... }:
let
  inherit (config) wrapper;
in
{
  flake.wrapper.builder-parts.configTree =
    {
      config,
      formats,
      lib,
      runCommand,
    }:
    let
      inherit (config)
        settings
        tuiSettings
        ;
      json = formats.json { };

      installJson =
        name: value:
        if value == { } then
          "test -e ${name} || echo '{}' > ${name}"
        else
          ''
            if [[ -e ${name} ]]; then
              echo "Conflicting ${name}: use either a supplied file or generated settings" >&2
              exit 1
            fi
            cp ${json.generate name value} ${name}
          '';
    in
    runCommand "opencode-config" { } ''
      mkdir -p "$out/opencode"
      cd "$out/opencode"
      ${wrapper.config.install { inherit config lib; }}
      ${installJson "opencode.json" settings}
      ${installJson "cli.json" tuiSettings}
    '';
}
