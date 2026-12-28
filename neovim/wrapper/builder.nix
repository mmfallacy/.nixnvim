{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.finalPackage = lib.mkOption {
        type = lib.types.package;
        readOnly = true;
      };

      config.finalPackage = pkgs.symlinkJoin {
        pname = config.name;
        version = config.package.version;
        paths = lib.flatten [
          config.launcher
          (lib.optional config.desktopEntry config.desktopItem)
        ];
        passthru = { inherit (config) configTree; };
        meta.mainProgram = config.name;
      };
    };
}
