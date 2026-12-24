# UnifiOS Server config.
{
  lib,
  config,
  inputs,
  pkgs,
  ...
}: let
  cfg = config.systemSettings.unifiOsServer;
in {
  options.systemSettings.unifiOsServer = {
    enable = lib.mkEnableOption "Enable UnifiOS Server";
    uosSystemIP = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "UnifiOS server system IP";
    };
  };

  imports = [
    inputs.unifi-os-server.nixosModules.unifi-os-server
  ];

  config = lib.mkIf cfg.enable {
    # TODO - Should not be tying this to Unifi.
    virtualisation.podman.enable = true;
    virtualisation.oci-containers.backend = "podman";

    services.unifi-os-server = {
      enable = true;
      inherit (cfg) uosSystemIP;
      openFirewallUiPort = true;
      openFirewallServicePorts = true;
    };
  };
}
