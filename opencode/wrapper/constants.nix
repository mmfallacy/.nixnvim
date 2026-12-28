{
  wrapper.module =
    { lib, ... }:
    {
      options.constants = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = { };
        description = "Shared Nix values available to modules through config.constants.";
      };
    };
}
