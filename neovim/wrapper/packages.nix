{
  wrapper.module =
    { config, lib, ... }:
    {
      options.runtimePackages = lib.mkOption {
        type = lib.types.listOf lib.types.package;
        default = [ ];
        description = "Fallback tools for Neovim. Project dev shells take precedence.";
      };

      config.wrapperArgs = lib.optionals (config.runtimePackages != [ ]) [
        "--suffix"
        "PATH"
        ":"
        (lib.makeBinPath config.runtimePackages)
      ];
    };
}
