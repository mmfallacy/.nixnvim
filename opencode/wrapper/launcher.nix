{ config, ... }:
let
  inherit (config.wrapper) launcher;
in
{
  wrapper.module =
    { lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.package = mkOption {
        type = types.package;
        default = pkgs.opencode;
      };
      options.name = mkOption {
        type = types.addCheck types.str (name: builtins.match "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*" name != null);
        default = "opencode";
        example = "opencode-work";
        description = "Executable name used to derive the default instance directory.";
      };
      options.extraEnv = mkOption {
        type = types.addCheck (types.attrsOf types.str) (
          env: lib.all (key: builtins.match "[A-Za-z_][A-Za-z0-9_]*" key != null) (builtins.attrNames env)
        );
        default = { };
      };
      options.wrapperArgs = mkOption {
        type = types.listOf types.str;
        default = [ ];
        description = "Additional makeWrapper arguments, applied after extraEnv.";
      };
    };

  wrapper.launcher.env = { config, ... }: config.extraEnv;
  wrapper.launcher.args = { config, ... }: config.wrapperArgs;

  wrapper.launcher.build =
    context@{
      config,
      pkgs,
      lib,
      ...
    }:
    let
      packages = launcher.packages context;
      pathArgs = lib.optionals (packages != [ ]) [
        "--prefix"
        "PATH"
        ":"
        (lib.makeBinPath packages)
      ];
      envArgs = lib.concatLists (
        lib.mapAttrsToList (key: value: [
          "--set"
          key
          value
        ]) (launcher.env context)
      );
      instanceArgs = [
        "--unset"
        "OPENCODE_DB"
        "--run"
        ''
          instance="''${XDG_STATE_HOME:-$HOME/.local/state}/opencode-instances/${config.name}"
          export XDG_DATA_HOME="$instance/data"
          export XDG_STATE_HOME="$instance/state"
          export XDG_CACHE_HOME="$instance/cache"
        ''
      ];
      flags = pathArgs ++ envArgs ++ instanceArgs ++ launcher.args context;
    in
    pkgs.runCommand "${config.name}-wrapped"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
      }
      ''
        mkdir -p "$out/bin"
        makeWrapper ${config.package}/bin/opencode "$out/bin/${config.name}" ${lib.escapeShellArgs flags}
      '';
}
