# Nix settings.
{
  lib,
  config,
  systemName,
  ...
}: let
  cfg = config.systemSettings.nix;
in {
  options.systemSettings.nix = {
    enable = lib.mkEnableOption "Enabled default Nix config";
  };

  config = lib.mkIf cfg.enable {
    # Enable flakes.
    nix.settings.experimental-features = ["nix-command" "flakes"];

    # Set a variable such that the rebuild script remembers the target config.
    environment.variables = {
      NIXOS_SYSTEM_FLAKE_CONFIGURATION = systemName;
    };
  };
}
