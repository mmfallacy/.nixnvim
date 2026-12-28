{
  wrapper.module =
    { lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
      file = types.submodule (
        {
          config,
          options,
          name,
          ...
        }:
        let
          storeName = lib.pipe name [
            builtins.baseNameOf
            (baseName: "opencode-${baseName}")
            lib.strings.sanitizeDerivationName
          ];
        in
        {
          options = {
            source = mkOption { type = types.path; };
            text = mkOption { type = types.str; };
            generator = mkOption { type = types.functionTo types.str; };
            value = mkOption { type = types.anything; };
          };

          config = lib.mkMerge [
            (lib.mkIf options.generator.isDefined { text = config.generator config.value; })
            (lib.mkIf options.text.isDefined { source = pkgs.writeText storeName config.text; })
          ];
        }
      );
    in
    {
      options.files = mkOption {
        type = types.attrsOf file;
        default = { };
        description = "Files and directories keyed by relative config path. Set source, text, or generator and value.";
      };
    };

  wrapper.config.install =
    { config, lib, ... }:
    let
      invalid =
        part:
        builtins.elem part [
          ""
          "."
          ".."
        ];
      installFile =
        name: file:
        if lib.any invalid (lib.splitString "/" name) then
          throw "files.${name}: expected a relative path without empty, '.' or '..' components"
        else
          ''
            target=${lib.escapeShellArg name}
            mkdir -p -- "$(dirname -- "$target")"
            cp -RLT -- ${lib.escapeShellArg "${file.source}"} "$target"
            chmod -R u+w -- "$target"
          '';
    in
    lib.concatStrings (lib.mapAttrsToList installFile config.files);
}
