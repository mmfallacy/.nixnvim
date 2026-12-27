{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.serviceSettings = mkOption {
        type = types.submodule {
          freeformType = (pkgs.formats.json { }).type;
          options.port = mkOption {
            type = types.ints.between 1 65535;
            description = "Managed service port for this instance.";
          };
          options.password = mkOption {
            type = types.nonEmptyStr;
            description = "Service password, stored verbatim in the Nix store.";
          };
        };
        description = "Complete settings written to service.json.";
      };

      config.files."service.json" = {
        generator = builtins.toJSON;
        value = config.serviceSettings;
      };
    };
}
