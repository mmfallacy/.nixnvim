{ config, pkgs, ... }:
{
  extraPackages =
    let
      devforge = pkgs.writeShellApplication {
        name = "devforge";
        text = ''
          exec zellij --layout dev "$@"
        '';
      };
    in
    [
      devforge
    ];

  layouts.dev = ''
    layout {
      default_tab_template {
        children
        pane size=1 borderless=true {
          plugin location="compact-bar"
        }
      }

      tab name="OpenCode" focus=true {
        pane command=${builtins.toJSON config.constants.opencode}
      }

      tab name="Neovim" {
        pane command=${builtins.toJSON config.constants.nvim}
      }
    }
  '';
}
