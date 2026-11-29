{ lib, ... }:
{
  # Hardware-independent composition, also exercised by the preflight fixture.
  imports = [
    ../../../profiles/workstation
    ../../../profiles/caelestia
    ../../../profiles/desktop/zen.nix
    ../../../profiles/nvidia
    ../../../profiles/gaming
  ];
  networking.hostName = "aorus";
  services.displayManager.defaultSession = lib.mkForce "hyprland";
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  hardware = {
    enableRedistributableFirmware = true;
    cpu.intel.updateMicrocode = true;
    bluetooth.settings.General.ControllerMode = lib.mkForce "dual";
  };
  # Modern compositors negotiate the NVIDIA renderer/cursors and XWayland;
  # laptop-specific legacy WLR/SDL overrides are kept on the Dell host only.
  # New installation uses the pinned NixOS 26.05 release; this is deliberately
  # selected for AORUS, independently of the Dell's historical stateVersion.
  system.stateVersion = "26.05";
}
