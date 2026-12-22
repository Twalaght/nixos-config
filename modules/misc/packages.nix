# Common system packages.
{
  lib,
  config,
  pkgs,
  systemType,
  ...
}: let
  cfg = config.systemSettings.packages.common;
in {
  options.systemSettings.packages.common = {
    enable = lib.mkEnableOption "Enable default system packages";
  };

  config = lib.mkIf cfg.enable {
    # Common system packages.
    environment.systemPackages =
      (with pkgs; [
        # Nix ecosystem.
        alejandra
        sops
        statix

        # Standard system packages.
        bash
        fastfetch
        file
        git
        htop
        neovim
        pciutils
        pre-commit
        ranger
        shellcheck
        stow
        wget
        zsh
      ])
      ++ lib.optionals (systemType != "darwin") (with pkgs; [
        # Not available on Darwin, not needed.
        busybox
      ]);
  };
}
