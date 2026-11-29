# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{
  pkgs,
  lib,
  config,
  inputs,
  self,
  ...
}:
let
  niriConfig = pkgs.writeText "xana-niri-config.kdl" (
    builtins.replaceStrings
      [ "@HOST_OUTPUTS@" ''spawn "brave"'' ]
      [
        (lib.removeSuffix "\n" config.workstation.niri.outputConfig)
        ''spawn "${config.environment.sessionVariables.BROWSER}"''
      ]
      (builtins.readFile (self + "/dotfiles/niri/config.kdl"))
  );
  niriOnly = pkgs.writeShellScript "in-niri-session" ''
    case "''${XDG_CURRENT_DESKTOP:-}" in
      niri|niri:*) exit 0 ;;
      *) exit 1 ;;
    esac
  '';
in
{
  imports = [
    inputs.dms.nixosModules.dank-material-shell
    inputs.dank-greeter.nixosModules.default
    ./dms
  ];
  options.workstation.niri.outputConfig = lib.mkOption {
    type = lib.types.lines;
    default = "";
    description = "Host-specific Niri output configuration, inserted into the shared layout.";
  };
  config = lib.mkMerge [
    {
      environment.systemPackages = [ pkgs.xwayland-satellite ];
      programs = {
        niri.enable = true;
        dms-greeter = {
          enable = true;
          compositor.name = "niri";
          configHome = config.users.users.w47nut.home;
          logs.save = true;
        };
        dank-material-shell = {
          enable = true;
          systemd.enable = true;
        };
      };
      system.build.workstation-niri-config = niriConfig;
      systemd.user = {
        tmpfiles.users.w47nut.rules = [
          "d %h/.config/niri 0700 - - -"
          "d %h/.config/niri/dms 0700 - - -"
          "L+ %h/.config/niri/config.kdl - - - - ${niriConfig}"
        ];
        services."xana-wallust-sync" = {
          description = "Sync Kitty colors with the current DMS wallpaper";
          after = [
            "graphical-session.target"
            "dms.service"
          ];
          wants = [ "dms.service" ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart =
              let
                script = pkgs.writeShellScript "xana-wallust-sync" ''
                  set -eu
                  export PATH=/run/current-system/sw/bin:$PATH

                  state_dir="$HOME/.local/state/xana"
                  last_file="$state_dir/last-wallpaper"
                  mkdir -p "$state_dir"

                  wallpaper="$(
                    dms ipc call wallpaper get 2>/dev/null \
                    | grep -Eo '/[^[:cntrl:]]+\.(png|jpg|jpeg|webp|bmp)' \
                    | tail -n 1
                  )"

                  [ -n "$wallpaper" ] || exit 0
                  [ -f "$wallpaper" ] || exit 0

                  previous="$(cat "$last_file" 2>/dev/null || true)"
                  if [ "$previous" = "$wallpaper" ] && [ -s "$HOME/.config/kitty/xana-wallust.conf" ]; then
                    exit 0
                  fi

                  wallust run "$wallpaper" --saturation 45
                  printf '%s\n' "$wallpaper" > "$last_file"

                  for socket in "$XDG_RUNTIME_DIR"/kitty-xana-*; do
                    [ -S "$socket" ] || continue
                    kitty @ --to "unix:$socket" set-colors --all --configured "$HOME/.config/kitty/xana-wallust.conf" || true
                  done
                '';
              in
              "${script}";
          };
        };

        timers."xana-wallust-sync" = {
          description = "Poll DMS wallpaper changes for Kitty recoloring";
          wantedBy = [ "timers.target" ];
          timerConfig = {
            OnBootSec = "20s";
            OnUnitActiveSec = "15s";
            Unit = "xana-wallust-sync.service";
            Persistent = true;
          };
        };
      };
    }
    # Isolate DMS on hosts offering both desktop sessions.
    (lib.mkIf config.programs.hyprland.enable {
      # DMS is a Niri service, not a generic graphical-session service. The
      # greeter is a separate user/process and is deliberately left untouched.
      systemd.user = {
        services.dms = {
          wantedBy = lib.mkForce [ "niri.service" ];
          partOf = lib.mkForce [ "niri.service" ];
          serviceConfig.ExecCondition = "${niriOnly}";
        };
        services.xana-wallust-sync = {
          wants = lib.mkForce [ ];
          partOf = [ "niri.service" ];
          serviceConfig.ExecCondition = "${niriOnly}";
        };
        timers.xana-wallust-sync = {
          wantedBy = lib.mkForce [ "niri.service" ];
          partOf = [ "niri.service" ];
        };
      };
    })
  ];
}
