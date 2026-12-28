{ pkgs, ... }:
{
  runtimePackages =
    with pkgs;
    lib.optionals (stdenv.hostPlatform.system != "aarch64-darwin") [
      xclip
      wl-clipboard
    ];
}
