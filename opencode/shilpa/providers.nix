{ config, ... }:
{
  # Sign in with /connect or select another provider's model with /models.
  settings.model = config.constants.models.smart;
}
