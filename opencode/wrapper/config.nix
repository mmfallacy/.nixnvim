{ config, lib, ... }:
{
  wrapper.config.build =
    context@{ pkgs, ... }:
    pkgs.runCommand "opencode-config" { } ''
      mkdir -p "$out/opencode"
      cd "$out/opencode"
      ${config.wrapper.config.install context}
    '';

  wrapper.launcher.env = { configTree, ... }: {
    XDG_CONFIG_HOME = lib.mkDefault "${configTree}";
  };
  wrapper.launcher.args = lib.mkBefore (_: [
    "--unset"
    "OPENCODE_CONFIG_DIR"
  ]);
}
