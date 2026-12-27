{ lib, ... }:
{
  wrapper.module =
    { lib, ... }:
    let
      inherit (lib) mkEnableOption mkOption types;
    in
    {
      options.dev.enable = mkEnableOption "OpenCode development mode using dev.configDir as XDG_CONFIG_HOME";
      options.dev.configDir = mkOption {
        type = types.strMatching "/.*";
        example = "/home/alice/work/config";
        description = ''
          Absolute XDG config root, required in dev mode. OpenCode reads its
          opencode/ subdirectory. Only missing files are copied on launch.
        '';
      };
    };

  wrapper.launcher.env =
    { config, ... }:
    lib.optionalAttrs config.dev.enable {
      XDG_CONFIG_HOME = config.dev.configDir;
    };

  wrapper.launcher.args = lib.mkBefore (
    {
      config,
      configTree,
      pkgs,
      ...
    }:
    let
      mkdir = "${pkgs.coreutils}/bin/mkdir";
      cp = "${pkgs.coreutils}/bin/cp";
    in
    lib.optionals config.dev.enable [
      "--run"
      ''
        target="$XDG_CONFIG_HOME/opencode"
        ${mkdir} -p -m 700 "$target" || exit 1
        (umask 077; ${cp} -R --update=none --no-preserve=mode ${configTree}/opencode/. "$target/") || exit 1
      ''
    ]
  );
}
