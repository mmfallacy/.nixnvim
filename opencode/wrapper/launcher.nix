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
      flags = pathArgs ++ envArgs ++ launcher.args context;
    in
    pkgs.runCommand "opencode-wrapped"
      {
        nativeBuildInputs = [ pkgs.makeWrapper ];
      }
      ''
        mkdir -p "$out/bin"
        makeWrapper ${config.package}/bin/opencode "$out/bin/opencode" ${lib.escapeShellArgs flags}
      '';
}
