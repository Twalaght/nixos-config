# Server specific config.
{
  lib,
  config,
  pkgs,
  systemName,
  systemVars,
  ...
}: let
  homelabId = 621;
in {
  imports = [
    ../../../modules
    ../../../secrets
    ../../../vars
    ./hardware-configuration.nix
  ];

  systemSettings = {
    grub.enable = true;
    unifiOsServer = {
      enable = true;
      inherit (systemVars) uosSystemIP;
    };
  };

  users = {
    groups.homelab.gid = homelabId;

    users.homelab = {
      isSystemUser = true;
      uid = homelabId;
      group = "homelab";
      description = "Service account for homelab services";
      home = "/var/lib/homelab";
      createHome = true;
      shell = pkgs.bashInteractive;
    };

    mantissa = {
      enable = true;
      extraGroups = ["homelab"];
    };
  };

  sops = {
    # Homelab service accounts sops key.
    age.sshKeyPaths = ["/var/lib/homelab/.ssh/.ssh/nixos_sops"];

    secrets =
      lib.genAttrs [
        "smb/wolfram"
        "gluetun/wireguard_addresses"
        "gluetun/wireguard_private_key"
        "gluetun_proxy/wireguard_addresses"
        "gluetun_proxy/wireguard_private_key"
      ] (_: {
        sopsFile = ../../../secrets/homelab.yaml;
        group = "homelab";
        mode = "0440";
      });
  };

  # Mount SMB shares from Wolfram for homelab.
  systemSettings.smb = let
    mkWolframShare = smbTarget: mountPoint: {
      inherit smbTarget mountPoint;
      uid = homelabId;
      gid = homelabId;
      credentialsPath = config.sops.secrets."smb/wolfram".path;
    };
  in {
    enable = true;
    shares = [
      (mkWolframShare "//10.25.0.196/toasterdog" "/mnt/wolfram")
      (mkWolframShare "//10.25.0.196/main/Media" "/mnt/wolfram_main_media")
      (mkWolframShare "//10.25.0.196/main/comics" "/mnt/wolfram_main_comics")
    ];
  };

  # Fix for virtual machine hardware passthrough.
  hardware.enableRedistributableFirmware = lib.mkDefault true;

  # Open ports for web hosting.
  networking.firewall.allowedTCPPorts = [80 443];
  networking.firewall.allowedUDPPorts = [80 443];

  # https://wiki.nixos.org/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "24.05";
}
