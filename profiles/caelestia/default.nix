# Optional Hyprland/Caelestia capability; each host selects its default session.
{
  pkgs,
  lib,
  inputs,
  config,
  ...
}:
let
  inherit (config.xana.caelestia) extraHyprlandConfig shellPatch;
  inherit (config.users.users.w47nut) home;
  wallpaperDir = "${home}/.local/share/wallpapers/community";
  inherit (pkgs.stdenv.hostPlatform) system;
  inherit (pkgs) hyprland; # 26.05 already includes Lua and native scrolling.
  directHyprlandSession =
    pkgs.runCommand "hyprland-direct-session"
      {
        passthru.providedSessions = [ "hyprland" ];
      }
      ''
        mkdir -p "$out/share/wayland-sessions"
        cp ${config.programs.hyprland.package}/share/wayland-sessions/hyprland.desktop \
          "$out/share/wayland-sessions/hyprland.desktop"
      '';
  fuzzelForCaelestia = pkgs.writeShellScript "caelestia-fuzzel" ''
    theme="''${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/theme/fuzzel.ini"
    if [ -r "$theme" ]; then
      exec ${pkgs.fuzzel}/bin/fuzzel --config "$theme" "$@"
    fi
    exec ${pkgs.fuzzel}/bin/fuzzel "$@"
  '';
  cli =
    (inputs.caelestia-shell.inputs.caelestia-cli.packages.${system}.default.override {
      discordBin = "equibop";
      qtctStyle = "Fusion";
    }).overrideAttrs
      (old: {
        # Upstream supplies a custom patchPhase without runHook postPatch.
        patchPhase = (old.patchPhase or "") + ''
          substituteInPlace src/caelestia/subcommands/{clipboard,emoji}.py \
            --replace-fail '"fuzzel"' '"${fuzzelForCaelestia}"'
        '';
      });
  shell =
    (inputs.caelestia-shell.packages.${system}.with-cli.override {
      caelestia-cli = cli;
      inherit hyprland;
    }).overrideAttrs
      (old: {
        patches =
          (old.patches or [ ]) ++ [ ./audio-status.patch ] ++ lib.optional (shellPatch != null) shellPatch;
        # Use NixOS's PAM stack (absolute module paths + unix_chkpwd wrapper),
        # not the bundled Arch pam_unix.so configuration.
        postPatch = (old.postPatch or "") + ''
          substituteInPlace modules/lock/Pam.qml \
            --replace-fail 'config: "passwd"' 'config: "caelestia"' \
            --replace-fail 'configDirectory: Quickshell.shellPath("assets/pam.d")' 'configDirectory: "/etc/pam.d"'
            substituteInPlace modules/bar/popouts/kblayout/KbLayoutModel.qml \
            --replace-fail '/usr/share/X11/xkb/rules/' '${pkgs.xkeyboard-config}/share/xkeyboard-config-2/rules/' \
            --replace-fail '"xmllint"' '"${lib.getExe' pkgs.libxml2 "xmllint"}"'
        '';
      });
  shortcuts = pkgs.writeShellApplication {
    name = "caelestia-shortcuts";
    runtimeInputs = [
      pkgs.python3
      pkgs.fuzzel
      hyprland
    ];
    text = ''
      exec python3 ${./shortcuts.py} "$@"
    '';
  };
  startShell = pkgs.writeShellScript "caelestia-session-start" ''
    export PATH=${
      lib.makeBinPath [
        shell
        cli
        pkgs.coreutils
        pkgs.systemd
        pkgs.dbus
      ]
    }:$PATH
    export XDG_STATE_HOME="''${XDG_STATE_HOME:-$HOME/.local/state}"
    dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE XDG_STATE_HOME
    # A user timer left over from a previous Niri login must not wake DMS.
    systemctl --user stop dms.service xana-wallust-sync.timer xana-wallust-sync.service
    first_start=0
    [ -s "$XDG_STATE_HOME/caelestia/scheme.json" ] || first_start=1
    if [ ! -s "$XDG_STATE_HOME/caelestia/wallpaper/path.txt" ]; then
      caelestia wallpaper -f "${../../assets/wallpapers/xana/forest.png}"
    fi
    if [ "$first_start" = 1 ]; then
      caelestia scheme set -n dynamic
    else
      # Re-render new/updated templates without discarding the user's palette.
      caelestia scheme set -n "$(caelestia scheme get -n)"
    fi
    exec caelestia shell -d
  '';
  dots = pkgs.runCommand "caelestia-hyprland-dotfiles" { } (
    ''
      cp -r ${inputs.caelestia-dots}/hypr $out
      chmod -R u+w $out
      substituteInPlace $out/hyprland/execs.lua \
        --replace-fail '/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1' '${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1' \
        --replace-fail 'hl.exec_cmd("/usr/lib/geoclue-2.0/demos/agent")' '-- Static Gammastep coordinates; no Geoclue demo agent on NixOS.' \
        --replace-fail 'sleep 1 && gammastep' 'sleep 1 && gammastep -l 27.84:-82.79' \
        --replace-fail 'caelestia shell -d' '${startShell}'
      # QtEngine is Arch-specific. Fusion + qt6ct is available declaratively.
      substituteInPlace $out/hyprland/env.lua \
        --replace-fail '"QT_QPA_PLATFORMTHEME", "qtengine"' '"QT_QPA_PLATFORMTHEME", "qt6ct"'
      # Reserve vertical arrows for monitor-local workspace navigation.
      substituteInPlace $out/hyprland/keybinds.lua \
        --replace-fail '{ "left", "right", "up", "down" }' '{ "left", "right" }' \
        --replace-fail 'workspace = "-1"' 'workspace = "r-1"' \
        --replace-fail 'workspace = "+1"' 'workspace = "r+1"' \
        --replace-fail 'workspace = "-10"' 'workspace = "r-10"' \
        --replace-fail 'workspace = "+10"' 'workspace = "r+10"'
    ''
    + lib.optionalString (extraHyprlandConfig != null) ''
      cat ${extraHyprlandConfig} >> "$out/hyprland.lua"
    ''
  );
  shellConfig = pkgs.writeText "caelestia-shell.json" (
    builtins.toJSON {
      general.apps = {
        terminal = [
          "kitty"
          "--config"
          "${home}/.config/caelestia/kitty.conf"
        ];
        explorer = [ "thunar" ];
      };
      paths.wallpaperDir = wallpaperDir;
      lock = {
        enableFprint = false;
        enableHowdy = false;
      };
      bar.workspaces = {
        perMonitor = true;
        showUnoccupied = false;
      };
    }
  );
  cliConfig = pkgs.writeText "caelestia-cli.json" (
    builtins.toJSON {
      toggles = {
        sysmon.btop.command = [
          "kitty"
          "--config"
          "${home}/.config/caelestia/kitty.conf"
          "--class"
          "btop"
          "--title"
          "btop"
          "-e"
          "btop"
        ];
        music.spotify.command = [ "spotify" ];
        communication.equibop.match = [
          { class = "equibop"; }
          { class = "Equibop"; }
        ];
      };
      theme = {
        enableTerm = false; # Do not recolor terminals outside this session.
        enableHypr = true;
        enableGtk = false; # Shared GTK/dconf belongs to the working fallback.
        enableFuzzel = false; # Dedicated custom template + CLI-only wrapper.
        # Avoid overwriting personal app configs, immutable btop links, /etc
        # browser policies or Arch-only QtEngine/Spicetify installations.
        enableQt = false;
        enableChromium = false;
        enableDiscord = false;
        enableSpicetify = false;
        enablePandora = false;
        enableBtop = false;
        enableNvtop = false;
        enableHtop = false;
        enableWarp = false;
        enableZed = false;
        enableCava = false;
        postHook = "${pkgs.writeShellScript "caelestia-theme-reload" ''
          ${pkgs.hyprland}/bin/hyprctl reload
          for socket in "$XDG_RUNTIME_DIR"/kitty-caelestia-*; do
            [ -S "$socket" ] || continue
            ${pkgs.kitty}/bin/kitty @ --to "unix:$socket" set-colors --all --configured \
              "''${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/theme/kitty.conf" || true
          done
        ''}";
      };
    }
  );
in
{
  imports = [
    {
      options.xana.caelestia = {
        extraHyprlandConfig = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Host Lua loaded after the Caelestia Hyprland configuration.";
        };
        shellPatch = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Optional patch to the Caelestia shell for this host.";
        };
      };
    }
  ];

  programs = {
    hyprland = {
      enable = true;
      package = hyprland;
      portalPackage = pkgs.xdg-desktop-portal-hyprland;
      withUWSM = false; # Upstream execs.lua owns shell/clipboard lifecycle.
    };
    dconf.enable = true;
    ydotool.enable = true;
  };
  services = {
    # The package also ships hyprland-uwsm.desktop when withUWSM is false.
    # NixOS exports every desktop file in sessionPackages, and DMS Greeter
    # offers that unusable entry. Export only our two supported launch modes.
    displayManager.sessionPackages = lib.mkForce (
      [ directHyprlandSession ] ++ lib.optional config.programs.niri.enable config.programs.niri.package
    );
    gnome.gnome-keyring.enable = true;
    power-profiles-daemon.enable = true;
  };
  security.pam.services.caelestia = { };
  hardware.i2c.enable = true;
  services.udev.packages = [ pkgs.brightnessctl ];
  users.users.w47nut.extraGroups = [
    "ydotool"
    "i2c"
  ];

  environment.systemPackages = with pkgs; [
    shell
    cli
    shortcuts
    polkit_gnome
    gnome-keyring
    gammastep
    trash-cli
    bluez
    cliphist
    wl-clipboard
    libnotify
    pwvucontrol
    mpv
    hyprpicker
    fuzzel
    jq
    xdg-user-dirs
    adw-gtk3
    qt6Packages.qt6ct
  ];
  fonts.packages = with pkgs; [
    rubik
    material-symbols
    nerd-fonts.caskaydia-cove
  ];

  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.Hyprland = {
      default = [
        "hyprland"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
    };
  };

  # Expose reproducible artifacts for isolated builds and config validation.
  system.build = {
    caelestia-shortcuts = shortcuts;
    caelestia-shell = shell;
    caelestia-cli = cli;
    caelestia-cli-config = cliConfig;
    caelestia-dotfiles = dots;
  };

  # Keep managed theme directories writable for the CLI's atomic writes.
  systemd.user = {
    tmpfiles.users.w47nut.rules = [
      "d %h/.local/share/wallpapers/community 0755 - - -"
    ]
    ++ map (
      name:
      "C %h/.local/share/wallpapers/community/${name} 0644 - - - ${../../assets/wallpapers/xana}/${name}"
    ) (builtins.attrNames (builtins.readDir ../../assets/wallpapers/xana))
    ++ [
      "d %h/.config/hypr 0700 - - -"
      "d %h/.config/hypr/scheme 0700 - - -"
      "L+ %h/.config/hypr/hyprland.lua - - - - ${dots}/hyprland.lua"
      "L+ %h/.config/hypr/variables.lua - - - - ${dots}/variables.lua"
      "L+ %h/.config/hypr/utils - - - - ${dots}/utils"
      "L+ %h/.config/hypr/hyprland - - - - ${dots}/hyprland"
      "L+ %h/.config/hypr/scheme/default.lua - - - - ${dots}/scheme/default.lua"
      "C %h/.config/hypr/scheme/current.lua 0600 - - - ${dots}/scheme/default.lua"
      "d %h/.config/caelestia 0700 - - -"
      "L+ %h/.config/caelestia/hypr-vars.lua - - - - ${./hypr-vars.lua}"
      "L+ %h/.config/caelestia/hypr-user.lua - - - - ${./hypr-user.lua}"
      "L+ %h/.config/caelestia/shortcut-descriptions.lua - - - - ${./shortcut-descriptions.lua}"
      "C %h/.config/caelestia/shell.json 0600 - - - ${shellConfig}"
      "L+ %h/.config/caelestia/cli.json - - - - ${cliConfig}"
      "L+ %h/.config/caelestia/kitty.conf - - - - ${./kitty.conf}"
      "d %h/.config/caelestia/templates 0700 - - -"
      "L+ %h/.config/caelestia/templates/kitty.conf - - - - ${./kitty-theme.conf}"
      "L+ %h/.config/caelestia/templates/fuzzel.ini - - - - ${./fuzzel-theme.ini}"
    ];
    services.caelestia-wallpaper-rotate = {
      description = "Rotate Caelestia wallpaper";
      serviceConfig = {
        Type = "oneshot";
        ExecCondition = "${pkgs.writeShellScript "check-caelestia-session" ''
          case "''${XDG_CURRENT_DESKTOP:-}" in
            Hyprland|Hyprland:*) ;;
            *) exit 1 ;;
          esac
          ${hyprland}/bin/hyprctl monitors >/dev/null 2>&1
        ''}";
        ExecStart = lib.mkDefault "${cli}/bin/caelestia wallpaper -r ${lib.escapeShellArg wallpaperDir}";
      };
    };
    timers.caelestia-wallpaper-rotate = {
      description = "Change Caelestia wallpaper every hour";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "hourly";
        Persistent = false;
      };
    };
  };
}
