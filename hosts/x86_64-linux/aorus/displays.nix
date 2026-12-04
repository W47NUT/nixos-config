{ config, pkgs, ... }:
let
  inherit (config.system.build) caelestia-cli;
  nwg-displays = pkgs.nwg-displays.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./nwg-displays.patch ];
  });
  displays = pkgs.writeShellScriptBin "aorus-displays" ''
    if [ -z "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
      exit 1
    fi
    export AORUS_MONITORS_CONF="$HOME/.config/hypr/aorus-monitors.conf"
    exec ${nwg-displays}/bin/nwg-displays \
      -m "$AORUS_MONITORS_CONF" \
      -w "$HOME/.config/hypr/aorus-workspaces.conf"
  '';
  wallpapers = pkgs.writeShellApplication {
    name = "aorus-wallpapers";
    runtimeInputs = [
      pkgs.hyprland
      pkgs.python3
      pkgs.zenity
      caelestia-cli
    ];
    text = ''
      exec python3 ${./wallpapers.py} "$@"
    '';
  };
  # desktop-file-validate's desktop registry does not include Hyprland.
  hyprlandLauncher =
    command: label: icon:
    pkgs.writeTextFile {
      name = "${command}.desktop";
      destination = "/share/applications/${command}.desktop";
      text = ''
        [Desktop Entry]
        Type=Application
        Name=${label}
        Exec=${command}
        Icon=${icon}
        OnlyShowIn=Hyprland;
        Categories=Settings;DesktopSettings;
      '';
    };
  lgWallpaper = pkgs.writeText "aorus-lg-wallpaper" "${../../../assets/wallpapers/xana/mountain.png}";
  acerWallpaper = pkgs.writeText "aorus-acer-wallpaper" "${
    ../../../assets/wallpapers/xana/desert.png
  }";
in
{
  xana.caelestia = {
    extraHyprlandConfig = ./hyprland.lua;
    shellPatch = ./wallpapers.patch;
  };

  environment.systemPackages = [
    displays
    wallpapers
    (hyprlandLauncher "aorus-displays" "Display Settings" "preferences-desktop-display")
    (hyprlandLauncher "aorus-wallpapers" "Monitor Wallpapers" "preferences-desktop-wallpaper")
  ];

  systemd.user = {
    tmpfiles.users.w47nut.rules = [
      "C %h/.config/hypr/aorus-monitors.lua 0600 - - - ${./monitors.lua}"
      "d %h/.local/state/caelestia/wallpaper/outputs 0700 - - -"
      "C %h/.local/state/caelestia/wallpaper/outputs/HDMI-A-1.txt 0600 - - - ${lgWallpaper}"
      "C %h/.local/state/caelestia/wallpaper/outputs/DP-1.txt 0600 - - - ${acerWallpaper}"
    ];
    services.caelestia-wallpaper-rotate.serviceConfig.ExecStart = "${wallpapers}/bin/aorus-wallpapers --rotate";
  };
}
