{ lib, ... }:
{
  imports = [
    ./configuration.nix
    ./hardware-configuration.nix
  ];

  # VFAT applies permissions at mount time. Keep the systemd-boot seed root-only.
  fileSystems."/boot".options = lib.mkForce [
    "fmask=0077"
    "dmask=0077"
  ];
}
