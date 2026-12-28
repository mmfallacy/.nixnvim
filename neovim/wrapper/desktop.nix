{
  wrapper.module =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config) name;
    in
    {
      options = {
        desktopEntry = lib.mkEnableOption "a desktop entry for this Neovim instance";
        desktopItem = lib.mkOption {
          type = lib.types.package;
          internal = true;
          readOnly = true;
        };
      };

      config.desktopItem = pkgs.makeDesktopItem {
        inherit name;
        desktopName = if name == "nvim" then "Neovim" else "Neovim (${name})";
        genericName = "Text Editor";
        icon = "nvim";
        tryExec = name;
        exec = "${name} %F";
        terminal = true;
        categories = [
          "Utility"
          "TextEditor"
          "Development"
        ];
        mimeTypes = [ "text/plain" ];
      };
    };
}
