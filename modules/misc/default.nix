{lib, ...}: {
  imports = [
    ./nix.nix
    ./packages.nix
  ];

  systemSettings = {
    nix.enable = lib.mkDefault true;
    packages.common.enable = lib.mkDefault true;
  };
}
