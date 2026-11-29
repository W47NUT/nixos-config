# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{ pkgs, self, ... }:
{
  imports = [ ./fonts.nix ];
  services = {
    xserver = {
      enable = true;

      xkb = {
        layout = "us";
        variant = "";
      };
    };
    upower.enable = true;

    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      pulse.enable = true;
      jack.enable = true;
    };

    printing.enable = true;
  };
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings.General.ControllerMode = "bredr";
    };
  };
  security.rtkit.enable = true;
  security.polkit.enable = true;
  programs.thunar.enable = true;
  environment = {
    sessionVariables = {
      BROWSER = "brave";
      DEFAULT_BROWSER = "brave";
      QS_ICON_THEME = "Papirus-Dark";

      # nixpkgs
      NIXOS_OZONE_WL = "1";
      NIXOS_XDG_OPEN_USE_PORTAL = "1";

      # wlroots: https://github.com/swaywm/wlroots/blob/master/docs/env_vars.md
      WLR_NO_HARDWARE_CURSORS = "1";
      WLR_RENDERER = "vulkan";
      WLR_DRM_NO_ATOMIC = "1";

      # QT
      QT_QPA_PLATFORM = "wayland";
      QT_AUTO_SCREEN_SCALE_FACTOR = "1";
      QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";

      # GTK
      GTK_USE_PORTAL = "1";

      # SDL
      SDL_VIDEODRIVER = "wayland";

      # Clutter
      CLUTTER_BACKEND = "wayland";

      # Mozilla
      MOZ_ENABLE_WAYLAND = "1";
    };
    systemPackages = with pkgs; [
      papirus-icon-theme
      hicolor-icon-theme
      wallust
    ];
  };
  users.users.w47nut = {
    packages = with pkgs; [
      bitwarden-desktop
      vesktop
      signal-desktop
      telegram-desktop
      element-desktop
      kitty
      fuzzel
      ranger
      brave
      hyprpicker
      swaynotificationcenter
      nautilus
      avizo
      swaylock
      lsd
      vivid
      awww
      unzip
      ueberzugpp
      obsidian
      spotify
      btop
      wl-clipboard
      cliphist
      protonmail-desktop
      starship
      wallust

      # pick which you like most
      bluez
      blueman
      bluetuith

      bibata-cursors
      glib
    ];
  };
  xdg = {
    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      config.common.default = "*";
      extraPortals = with pkgs; [ xdg-desktop-portal-gnome ];
    };

    mime.enable = true;
    icons.enable = true;
    menus.enable = true;
    autostart.enable = true;
    sounds.enable = true;
    terminal-exec.enable = true;
  };
  # Preserve the inherited Bitwarden dependency exception; remediation is separate.
  nixpkgs.config.permittedInsecurePackages = [ "electron-39.8.10" ];
  systemd.user.tmpfiles.users.w47nut.rules = [
    "L+ %h/.local/share/fonts       - - - - /run/current-system/sw/share/X11/fonts"
    "L+ %h/.config/waybar - - - - ${self + "/dotfiles/waybar"}"
    "d %h/.config/kitty 0700 - - -"
    "L+ %h/.config/kitty/kitty.conf - - - - ${self + "/dotfiles/kitty/kitty.conf"}"
    "f %h/.config/kitty/xana-wallust.conf 0600 - - -"
    "d %h/.config/wallust 0700 - - -"
    "d %h/.config/wallust/templates 0700 - - -"
    "L+ %h/.config/wallust/wallust.toml - - - - ${self + "/dotfiles/wallust/wallust.toml"}"
    "L+ %h/.config/wallust/templates/kitty.conf - - - - ${
      self + "/dotfiles/wallust/templates/kitty.conf"
    }"
    "d %h/.local/share/icons 0755 - - -"
    "L+ %h/.local/share/icons/xana-evolution-emblem.svg - - - - ${
      self + "/assets/icons/xana-evolution-emblem.svg"
    }"
    "d %h/.local/share/wallpapers 0755 - - -"
    "L+ %h/.local/share/wallpapers/xana - - - - ${self + "/assets/wallpapers/xana"}"
  ];
}
