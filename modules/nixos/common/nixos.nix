# NixOS system settings.
{
  lib,
  config,
  ...
}: let
  cfg = config.systemSettings.nixos;
in {
  options.systemSettings.nixos = {
    enable = lib.mkEnableOption "Enabled default NixOS system config";
    hardwareClockInLocalTime = lib.mkOption {
      type = lib.types.nullOr lib.types.bool;
      default = null;
      description = "Set if the hardware clock should be read in local time";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      # Manage users imperatively after initial setup.
      users.mutableUsers = true;
    })

    (lib.mkIf (cfg.hardwareClockInLocalTime != null) {
      # Read the hardware clock in local time if required.
      time.hardwareClockInLocalTime = cfg.hardwareClockInLocalTime;
    })
  ];
}
