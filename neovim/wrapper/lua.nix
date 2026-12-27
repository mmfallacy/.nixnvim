{
  wrapper.module =
    { config, lib, ... }:
    let
      inherit (config.package) lua;
      inherit (lua.pkgs) luaLib;
      packages = config.extraLuaPackages lua.pkgs;
      luaEnv = lua.withPackages (_: packages);
    in
    {
      options.extraLuaPackages = lib.mkOption {
        type = lib.types.functionTo (lib.types.listOf lib.types.package);
        default = _: [ ];
        description = "Libraries from the selected Neovim's Lua package set.";
      };

      config.env = lib.optionalAttrs (packages != [ ]) {
        NIXFORGE_LUA_PATH = luaLib.genLuaPathAbsStr luaEnv;
        NIXFORGE_LUA_CPATH = luaLib.genLuaCPathAbsStr luaEnv;
      };
    };
}
