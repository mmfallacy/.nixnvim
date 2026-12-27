{ config, ... }:
{
  name = "shilpa";

  serviceSettings = {
    # Run standalone: the sample password is public in the Nix store.
    disabled = true;
    port = config.constants.port;
    password = "unused-example";
  };

  settings = {
    "$schema" = "https://opencode.ai/config.json";
    update = "disable";
    default_agent = "ask";
    permissions = [
      {
        action = "edit";
        resource = "*";
        effect = "ask";
      }
      {
        action = "shell";
        resource = "*";
        effect = "ask";
      }
    ];
  };

  files = {
    agents.source = ./agents;
    commands.source = ./commands;
  };
}
