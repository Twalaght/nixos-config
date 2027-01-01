# Enable Nix-Sops.
{inputs, ...}: {
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops.defaultSopsFormat = "yaml";
}
