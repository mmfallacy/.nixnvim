{
  wrapper.module =
    { lib, ... }:
    let
      packageList = description: lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        inherit description;
      };
    in
    {
      options.extraPackages = packageList "Packages exposed alongside OpenCode and on its PATH.";
      options.runtimePackages = packageList "Packages added only to OpenCode's PATH.";
    };

  wrapper.exposedPackages = { config, ... }: config.extraPackages;
  wrapper.launcher.packages = { config, ... }: config.extraPackages ++ config.runtimePackages;
}
