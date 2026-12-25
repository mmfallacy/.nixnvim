{
  flake.wrapper.builder-parts.configTree =
    {
      config,
      formats,
      lib,
      runCommand,
      writeText,
    }:
    let
      inherit (config)
        configDir
        files
        settings
        tuiSettings
        ;
      json = formats.json { };

      installFile =
        name: file:
        let
          invalid = part: part == "" || part == "." || part == "..";
          source = if file.source != null then file.source else writeText "opencode-file" file.text;
        in
        if lib.any invalid (lib.splitString "/" name) then
          throw "files.${name}: expected a relative path without empty, '.' or '..' components"
        else if (file.source == null) == (file.text == null) then
          throw "files.${name}: set exactly one of source or text"
        else
          ''
            target=${lib.escapeShellArg name}
            mkdir -p -- "$(dirname -- "$target")"
            cp -RLT -- ${lib.escapeShellArg "${source}"} "$target"
            chmod -R u+w -- "$target"
          '';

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
      ${lib.optionalString (configDir != null) ''
        cp -RL -- ${lib.escapeShellArg "${configDir}/."} .
        chmod -R u+w .
      ''}
      ${lib.concatStrings (lib.mapAttrsToList installFile files)}
      ${installJson "opencode.json" settings}
      ${installJson "cli.json" tuiSettings}
    '';
}
