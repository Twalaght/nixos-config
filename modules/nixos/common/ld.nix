{
  lib,
  config,
  pkgs,
  ...
}: let
  cfg = config.systemSettings.dynamicLinking;
in {
  options.systemSettings.dynamicLinking = {
    enable = lib.mkEnableOption "Enable running unpatched binaries which require linking";
  };

  config = lib.mkIf cfg.enable {
    # Allow running pre-compiled executables.
    programs.nix-ld.enable = true;
  };
}
