{
  flake.wrapper.options =
    { lib, pkgs, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.package = mkOption {
        type = types.package;
        default = pkgs.opencode;
      };

      options.extraPackages = mkOption {
        type = types.listOf types.package;
        default = [ ];
        description = "Packages exposed alongside OpenCode and on its PATH.";
      };
    };
}
