{
  flake.wrapper.builder-parts.configTree =
    {
      config,
      formats,
      linkFarm,
    }:
    let
      inherit (config) settings tuiSettings;
      json = formats.json { };
    in
    linkFarm "opencode-config" {
      "opencode/opencode.json" = json.generate "opencode.json" settings;
      "opencode/cli.json" = json.generate "cli.json" tuiSettings;
    };
}
