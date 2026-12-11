{lib, ...}: {
  imports = [
    ./nix.nix
  ];

  systemSettings = {
    nix.enable = lib.mkDefault true;
  };
}
