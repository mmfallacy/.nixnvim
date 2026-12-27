{ config, ... }:
let
  inherit (config) wrapper;
in
{
  flake.wrapper.builder-parts.configTree =
    {
      config,
      lib,
      runCommand,
    }:
    runCommand "opencode-config" { } ''
      mkdir -p "$out/opencode"
      cd "$out/opencode"
      ${wrapper.config.install { inherit config lib; }}
    '';
}
