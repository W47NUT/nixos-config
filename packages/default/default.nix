# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (c) 2025 midischwarz12
# Copyright (c) 2025 W47NUT

{
  pkgs,
  ...
}:

pkgs.writeShellApplication {
  name = "rebuild";
  runtimeInputs = [ pkgs.nh ];
  text = ''
    if [[ $# -ne 2 ]]; then
      echo "Usage: rebuild HOST {build|build-vm|repl|switch|boot|test}" >&2
      exit 2
    fi
    host="$1"
    action="$2"
    case "$action" in
      build|build-vm|repl|switch|boot|test) ;;
      *) echo "Unsupported action: $action" >&2; exit 2 ;;
    esac
    if [[ "$action" == repl ]]; then
      exec nh os repl --hostname "$host" /etc/nixos-config
    fi
    exec nh os "$action" --hostname "$host" /etc/nixos-config --no-write-lock-file
  '';
}
