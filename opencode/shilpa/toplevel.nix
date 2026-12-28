{ config, ... }:
{
  name = "shilpa";

  serviceSettings = {
    # Run standalone: the service password is public in the Nix store.
    disabled = true;
    port = config.constants.port;
    password = "unused-example";
  };

  files."AGENTS.md".text = ''
    In Build mode, orchestrate substantial tasks. Handle small changes directly.
    Delegate local code searches to explore, external research to scout, and
    independent implementation tasks to general workers. Run independent tasks
    in parallel. Give each worker a clear goal, exclusive files, and checks.
    Review their changes, integrate the results, and verify the combined work.
  '';

  settings = {
    "$schema" = "https://opencode.ai/config.json";
    default_agent = "build";
    agents = {
      build.model = config.constants.models.smart;
      general.model = config.constants.models.worker;
      explore.model = config.constants.models.fast;
      title.model = config.constants.models.fast;
      scout = {
        mode = "subagent";
        model = config.constants.models.fast;
        description = "Research external libraries, documentation, and upstream code.";
        system = ''
          Use Context7, DeepWiki, and web sources to answer the assigned question.
          Prefer primary sources, cite links, and flag version mismatches or uncertainty.
        '';
        permissions = map (action: {
          inherit action;
          resource = "*";
          effect = "deny";
        }) [ "edit" "shell" "subagent" ];
      };
    };
    policies = [
      {
        action = "provider.use";
        resource = "*";
        effect = "deny";
      }
      {
        action = "provider.use";
        resource = "openai";
        effect = "allow";
      }
    ];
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
}
