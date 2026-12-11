{
  systemType,
  lib,
  ...
}: {
  imports =
    [
      ./misc
      ./nixos
      ./users
    ]
    ++ lib.optional (systemType == "wsl") ./wsl;
}
