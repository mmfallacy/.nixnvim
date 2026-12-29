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

      fragment = lib.mkOption {
        type = lib.types.lines;
        default = "";
      };

      withNewline = text: lib.optionalString (text != "") (lib.removeSuffix "\n" text + "\n");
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
          type = lib.types.coercedTo lib.types.lines (value: { append = value; }) (
            lib.types.submodule {
              options.prepend = fragment;
              options.append = fragment;
            }
          );
          default = { };
          description = "Raw KDL to prepend or append to the generated settings. A string appends.";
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
            prepend = withNewline config.extraConfig.prepend;
            append = withNewline config.extraConfig.append;
            passAsFile = [
              "prepend"
              "append"
            ];
          }
          ''
            mkdir -p "$out"
            cat "$prependPath" "$settings" "$appendPath" > "$out/config.kdl"
            ln -s ${config.layoutDir} "$out/layouts"
          '';
    };
}
