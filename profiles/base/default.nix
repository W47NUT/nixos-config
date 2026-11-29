# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{ pkgs, ... }:
{
  networking = {
    networkmanager.enable = true;
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  time.timeZone = "America/New_York";

  i18n = {
    defaultLocale = "en_US.UTF-8";

    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };
  services.openssh.enable = true;
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };
  security = {
    apparmor = {
      enable = true;
      policies = { };
    };
    audit = {
      enable = true;
      rules = [ ];
    };
    auditd.enable = true;
  };
  documentation = {
    enable = true;
    man.enable = true;
    nixos.enable = true;
    dev.enable = true;
    doc.enable = true;
    info.enable = true;
  };
  nixpkgs.config.allowUnfree = true;
  users.users.w47nut = {
    isNormalUser = true;
    description = "W47NUT";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };
  environment.systemPackages = with pkgs; [
    tailscale
    man-pages
    man-pages-posix
  ];
}
