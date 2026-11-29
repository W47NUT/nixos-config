{ config, pkgs, ... }:
{
  # RTX 3070 Ti (Ampere), one discrete GPU; no PRIME/iGPU configuration.
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    open = true;
    modesetting.enable = true;
    nvidiaSettings = true;
    powerManagement = {
      enable = true;
      finegrained = false;
    };
  };
  environment.systemPackages = [ pkgs.vulkan-tools ];
  # Normal driver compute capability is retained. No CUDA package set or AI service.
}
