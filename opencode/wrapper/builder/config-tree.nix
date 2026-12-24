{
  flake.wrapper.builder-parts.configTree =
    {
      formats,
      linkFarm,
      settings,
      tuiSettings,
    }:
    let
      json = formats.json { };
    in
    linkFarm "opencode-config" {
      "opencode/opencode.json" = json.generate "opencode.json" settings;
      "opencode/cli.json" = json.generate "cli.json" tuiSettings;
    };
}
