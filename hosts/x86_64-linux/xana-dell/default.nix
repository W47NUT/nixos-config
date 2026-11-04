{
  pkgs,
  lib,
  inputs,
  ...
}:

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
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  environment.sessionVariables = {
    BROWSER = lib.mkForce "zen-beta";
    DEFAULT_BROWSER = lib.mkForce "zen-beta";
  };

  # The beta package installs share/applications/zen-beta.desktop.
  xdg.mime.defaultApplications = {
    "x-scheme-handler/http" = "zen-beta.desktop";
    "x-scheme-handler/https" = "zen-beta.desktop";
    "text/html" = "zen-beta.desktop";
    "application/xhtml+xml" = "zen-beta.desktop";
  };

  services.tailscale.enable = true;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "26.05";
}
