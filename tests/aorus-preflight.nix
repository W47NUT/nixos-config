# Build-only fixture: exercises all AORUS software without inventing real disks.
# This is NOT an installation target and is never exported in nixosConfigurations.
{ inputs, self }:
inputs.nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  specialArgs = { inherit inputs self; };
  modules = [
    ../hosts/x86_64-linux/aorus/configuration.nix
    (
      { lib, ... }:
      {
        boot = {
          loader = {
            systemd-boot.enable = lib.mkForce false;
            efi.canTouchEfiVariables = lib.mkForce false;
            grub.enable = false;
          };
          initrd.availableKernelModules = [
            "nvme"
            "xhci_pci"
          ];
        };
        fileSystems."/" = {
          device = "none";
          fsType = "tmpfs";
        };
        nixpkgs.hostPlatform = "x86_64-linux";
        system.nixos.label = "aorus-PREFLIGHT-DO-NOT-INSTALL";
      }
    )
  ];
}
