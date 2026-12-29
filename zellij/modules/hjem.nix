{ packages }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom.home.zellij;
  devforge = pkgs.writeShellApplication {
    name = "devforge";
    text = ''
      exec ${lib.getExe cfg.package} --layout dev "$@"
    '';
  };
in
{
  options.custom.home.zellij = {
    enable = lib.mkEnableOption "Zellij";

    package = lib.mkOption {
      type = lib.types.package;
      default = packages.${pkgs.stdenv.hostPlatform.system}.zellijrc;
      description = "Wrapped Zellij package to install.";
    };

    enableZshIntegration = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Start Zellij automatically in interactive Zsh terminals.";
    };

    attachExistingSession = lib.mkEnableOption "attaching to an existing session on startup";

    exitShellOnExit = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Exit the parent shell when the automatically started Zellij exits.";
    };
  };

  config = lib.mkIf cfg.enable {
    packages = [
      cfg.package
      devforge
    ];

    files = lib.mkIf cfg.enableZshIntegration {
      ".zshrc".text = lib.mkOrder 200 ''
        export ZELLIJ_AUTO_ATTACH=${lib.boolToString cfg.attachExistingSession}
        export ZELLIJ_AUTO_EXIT=${lib.boolToString cfg.exitShellOnExit}
        eval "$(${lib.getExe cfg.package} setup --generate-auto-start zsh)"
      '';
    };
  };
}
