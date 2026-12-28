{ inputs, ... }:
{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      kdl = inputs.shared-lib.lib.kdl { inherit pkgs; };
    in
    {
      options = {
        settings = lib.mkOption {
          inherit (kdl) type;
          default = { };
          description = ''
            Zellij settings rendered to config.kdl. Use _args for arguments,
            _props for properties and _children for ordered or repeated nodes.
          '';
          example.keybinds.normal.bind = {
            _args = [ "Alt n" ];
            NewPane = { };
          };
        };

        extraConfig = lib.mkOption {
          type = lib.types.lines;
          default = "";
          description = "Raw KDL appended after the generated settings.";
        };

        configTree = lib.mkOption {
          type = lib.types.package;
          readOnly = true;
          description = "Generated Zellij configuration directory.";
        };
      };

      config.configTree =
        pkgs.runCommand "zellij-config"
          {
            settings = kdl.generate "config.kdl" config.settings;
            inherit (config) extraConfig;
            passAsFile = [ "extraConfig" ];
          }
          ''
            mkdir -p "$out"
            cat "$settings" "$extraConfigPath" > "$out/config.kdl"
          '';
    };
}
