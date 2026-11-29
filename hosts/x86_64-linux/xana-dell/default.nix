{
  lib,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../../profiles/workstation
    ../../../profiles/caelestia
    ../../../profiles/desktop/zen.nix
  ];

  networking.hostName = "xana-dell";

  # Host choices, rather than hidden defaults in a shared capability.
  services.displayManager.defaultSession = lib.mkForce "niri";
  workstation.niri.outputConfig = builtins.readFile ./niri-outputs.kdl;
  # Preserve the laptop's existing compatibility policy without imposing it on
  # the NVIDIA desktop. Retune only with real Dell session testing.
  hardware.bluetooth.settings.General.ControllerMode = "bredr";
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    WLR_RENDERER = "vulkan";
    WLR_DRM_NO_ATOMIC = "1";
    SDL_VIDEODRIVER = "wayland";
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  system.stateVersion = "26.05";
}
