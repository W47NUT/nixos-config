{
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../../profiles/workstation
    ../../../profiles/caelestia
    ../../../profiles/desktop/zen.nix
  ];

  networking.hostName = "xana-dell";

  environment.systemPackages = [ pkgs.ripgrep ];
  # Host choices, rather than hidden defaults in a shared capability.
  services.displayManager.defaultSession = lib.mkForce "niri";
  workstation.niri.outputConfig = builtins.readFile ./niri-outputs.kdl;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "26.05";
}
