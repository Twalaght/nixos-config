{
  lib,
  config,
  ...
}: let
  cfg = config.systemSettings.common;
in {
  options.systemSettings.common = {
    default = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Default enable value for all common NixOS options";
    };
  };

  imports = [
    ./docker.nix
    ./ld.nix
    ./locale.nix
    ./networking.nix
    ./nixos.nix
    ./python.nix
    ./security.nix
    ./sshd.nix
  ];

  config.systemSettings = {
    docker.enable = lib.mkDefault cfg.default;
    dynamicLinking.enable = lib.mkDefault cfg.default;
    locale.enable = lib.mkDefault cfg.default;
    networking.enable = lib.mkDefault cfg.default;
    nixos.enable = lib.mkDefault cfg.default;
    python.enable = lib.mkDefault cfg.default;
    security.enable = lib.mkDefault cfg.default;
    sshd.enable = lib.mkDefault cfg.default;
  };
}
