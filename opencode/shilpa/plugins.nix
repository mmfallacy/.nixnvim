{ pkgs, ... }:
{
  extraPackages = [ pkgs.rtk ];

  plugins = {
    yolo.source = ./plugins/yolo;
    rtk.source = ./plugins/rtk;
    shellhook.source = ./plugins/shellhook;
  };
}
