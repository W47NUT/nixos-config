{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../../profiles/xana
    ../../../profiles/caelestia
  ];

  networking.hostName = "xana-dell";

  environment.systemPackages = [
    pkgs.codex
    pkgs.ripgrep
  ];

  services.tailscale.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "26.05";
}
