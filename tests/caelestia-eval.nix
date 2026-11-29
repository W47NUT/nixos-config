# Run with: nix eval --impure --json --expr 'import ./tests/caelestia-eval.nix { flake = builtins.getFlake (toString ./.); }'
{ flake }:
let
  dell = flake.nixosConfigurations.xana-dell.config;
  aorus = flake.nixosConfigurations.aorus.config;
  contains = builtins.elem;
in
assert dell.programs.hyprland.enable;
assert dell.programs.niri.enable;
assert dell.programs.dank-material-shell.enable;
assert dell.programs.dms-greeter.enable;
assert dell.services.displayManager.defaultSession == "niri";
assert import ./workstation-invariants.nix { inherit flake; };
assert dell.security.pam.services ? caelestia;
assert contains "niri.service" dell.systemd.user.services.dms.partOf;
assert !(contains "graphical-session.target" dell.systemd.user.services.dms.wantedBy);
assert dell.systemd.user.services.xana-wallust-sync.wants == [ ];
assert contains "niri.service" dell.systemd.user.timers.xana-wallust-sync.partOf;
{
  dell = dell.system.build.toplevel.drvPath;
  aorus = aorus.system.build.toplevel.drvPath;
  hyprland = dell.programs.hyprland.package.version;
  portal = dell.programs.hyprland.portalPackage.version;
}
