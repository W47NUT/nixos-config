{ flake }:
let
  inherit (flake.inputs.nixpkgs) lib;
  dell = flake.nixosConfigurations.xana-dell.config;
  aorus = flake.nixosConfigurations.aorus.config;
  common =
    c:
    c.programs.hyprland.enable
    && c.programs.niri.enable
    && c.programs.dank-material-shell.enable
    && c.programs.dms-greeter.enable
    && !c.programs.hyprland.withUWSM
    && !c.programs.uwsm.enable
    &&
      builtins.sort builtins.lessThan c.services.displayManager.sessionData.sessionNames == [
        "hyprland"
        "niri"
      ]
    && c.environment.sessionVariables.BROWSER == "zen-beta"
    && c.virtualisation.docker.enable
    && c.services.openssh.enable
    && c.services.tailscale.enable
    && c.networking.networkmanager.enable
    && builtins.elem "niri.service" c.systemd.user.services.dms.partOf
    && !(builtins.elem "graphical-session.target" c.systemd.user.services.dms.wantedBy)
    && c.systemd.user.services.xana-wallust-sync.wants == [ ]
    && builtins.elem "niri.service" c.systemd.user.timers.xana-wallust-sync.partOf
    && c.security.pam.services ? caelestia
    && (c.nixpkgs.config.permittedInsecurePackages or [ ]) == [ ];
  aorusPackages = aorus.environment.systemPackages ++ aorus.users.users.w47nut.packages;
  names = map (p: lib.toLower (lib.getName p)) aorusPackages;
  versionsOf = name: map lib.getVersion (builtins.filter (p: lib.getName p == name) aorusPackages);
  forbidden =
    name:
    builtins.any (word: lib.hasInfix word name) [
      "ollama"
      "comfyui"
      "hermes"
      "codex"
      "llama-cpp"
      "vllm"
      "open-webui"
    ];
in
assert
  builtins.attrNames flake.nixosConfigurations == [
    "aorus"
    "xana-dell"
  ];
assert common dell && common aorus;
assert dell.services.displayManager.defaultSession == "niri";
assert dell.system.stateVersion == "26.05";
assert aorus.services.displayManager.defaultSession == "hyprland";
assert aorus.hardware.graphics.enable && aorus.hardware.graphics.enable32Bit;
assert aorus.hardware.nvidia.open && aorus.hardware.nvidia.modesetting.enable;
assert
  aorus.hardware.nvidia.package.drvPath == aorus.boot.kernelPackages.nvidiaPackages.stable.drvPath;
assert aorus.services.xserver.videoDrivers == [ "nvidia" ];
assert aorus.programs.steam.enable && aorus.programs.gamemode.enable;
assert builtins.all (name: builtins.elem name names) [
  "xivlauncher"
  "mangohud"
  "winetricks"
];
# A second version would compete for the same application launchers.
assert versionsOf "lutris" == [ "0.5.23" ];
assert versionsOf "wowup-cf" == [ "2.25.5" ];
assert !(aorus.nixpkgs.config.cudaSupport or false);
assert !aorus.services.ollama.enable;
assert !(builtins.any forbidden names);
assert !(builtins.any forbidden (builtins.attrNames aorus.systemd.services));
assert !(builtins.any forbidden (builtins.attrNames aorus.systemd.user.services));
assert aorus.boot.loader.systemd-boot.enable;
assert aorus.boot.loader.efi.canTouchEfiVariables;
assert aorus.system.stateVersion == "26.05";
assert aorus.fileSystems."/".fsType == "ext4";
assert aorus.fileSystems."/boot".fsType == "vfat";
assert aorus.swapDevices == [ ];
assert aorus.boot.initrd.luks.devices == { };
true
