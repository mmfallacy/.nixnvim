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
      layoutType = lib.types.either lib.types.lines kdl.type;
      validName = name: builtins.match "[a-zA-Z0-9_][a-zA-Z0-9_.+-]*" name != null;

      layoutFile =
        name: layout:
        let
          file = "${name}.kdl";
        in
        {
          name = file;
          path = if builtins.isString layout then pkgs.writeText file layout else kdl.generate file layout;
        };
    in
    {
      options = {
        layouts = lib.mkOption {
          type = lib.types.addCheck (lib.types.attrsOf layoutType) (
            layouts: lib.all validName (builtins.attrNames layouts)
          );
          default = { };
          description = "Named layouts as raw KDL or structured settings, keyed without the .kdl extension.";
        };

        layoutDir = lib.mkOption {
          type = lib.types.package;
          readOnly = true;
          description = "Generated Zellij layouts directory.";
        };
      };

      config.layoutDir = pkgs.linkFarm "zellij-layouts" (lib.mapAttrsToList layoutFile config.layouts);
    };
}
