{ pkgs, ... }:
let
  slurp = pkgs.slurp.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./slurp-pointer-output.patch ];
  });
in
{
  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "xana-screenshot";
      runtimeInputs = [
        pkgs.coreutils
        pkgs.grim
        slurp
        pkgs.wl-clipboard
      ];
      text = ''
        case "''${1:-}" in
          region)
            geometry=$(slurp </dev/null) || exit 0
            set -- -g "$geometry"
            ;;
          monitor)
            output="''${2:-}"
            if [[ -z "$output" ]]; then
              output=$(timeout 2s slurp -P) || exit 1
            fi
            [[ -n "$output" ]] || exit 1
            set -- -o "$output"
            ;;
          *)
            echo "Usage: xana-screenshot region | monitor [output]" >&2
            exit 2
            ;;
        esac
        image=$(mktemp)
        trap 'rm -f -- "$image"' EXIT
        grim "$@" "$image"
        wl-copy --type image/png < "$image"
      '';
    })
  ];
}
