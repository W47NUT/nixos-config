# Evaluation-only snapshot: no system derivation paths or build-producing reads.
{
  source,
  host ? "xana-dell",
}:
let
  flake = builtins.getFlake ("path:" + source);
  c = flake.nixosConfigurations.${host}.config;
  packageInfo = p: {
    inherit (p) name;
    version = p.version or null;
    priority = p.meta.priority or 5;
  };
  unitInfo = u: {
    inherit (u)
      wantedBy
      partOf
      wants
      after
      serviceConfig
      ;
  };
  timerInfo = t: { inherit (t) wantedBy partOf timerConfig; };
in
{
  hosts = builtins.attrNames flake.nixosConfigurations;
  inherit (c.networking) hostName;
  inherit (c.system) stateVersion;
  platform = c.nixpkgs.hostPlatform.system;
  aliases = c.environment.shellAliases;
  inherit (c.environment) sessionVariables;
  packages = map packageInfo c.environment.systemPackages;
  userPackages = map packageInfo c.users.users.w47nut.packages;
  editorProviders = map packageInfo (
    builtins.filter (
      p:
      builtins.elem (flake.inputs.nixpkgs.lib.getName p) [
        "nvf-with-helpers"
        "neovim"
      ]
    ) c.environment.systemPackages
  );
  groups = c.users.users.w47nut.extraGroups;
  fonts = map packageInfo c.fonts.packages;
  filesystems = c.fileSystems;
  swap = c.swapDevices;
  boot = {
    inherit (c.boot) kernelParams;
    kernel = c.boot.kernelPackages.kernel.version;
    systemdBoot = c.boot.loader.systemd-boot.enable;
    efiVariables = c.boot.loader.efi.canTouchEfiVariables;
  };
  services = {
    networkmanager = c.networking.networkmanager.enable;
    ssh = c.services.openssh.enable;
    tailscale = c.services.tailscale.enable;
    tailscaleRouting = c.services.tailscale.useRoutingFeatures;
    docker = c.virtualisation.docker.enable;
    pipewire = c.services.pipewire.enable;
    bluetooth = c.hardware.bluetooth.enable;
    ollama = c.services.ollama.enable;
  };
  desktop = {
    inherit (c.services.displayManager) defaultSession;
    hyprland = c.programs.hyprland.enable;
    niri = c.programs.niri.enable;
    dms = c.programs.dank-material-shell.enable;
    greeter = c.programs.dms-greeter.enable;
    portals = c.xdg.portal.config;
    mimeDefaults = c.xdg.mime.defaultApplications;
  };
  units = {
    dms = unitInfo c.systemd.user.services.dms;
    wallust = unitInfo c.systemd.user.services.xana-wallust-sync;
    wallpaper =
      if c.systemd.user.services ? caelestia-wallpaper-rotate then
        unitInfo c.systemd.user.services.caelestia-wallpaper-rotate
      else
        null;
    wallustTimer = timerInfo c.systemd.user.timers.xana-wallust-sync;
    wallpaperTimer =
      if c.systemd.user.timers ? caelestia-wallpaper-rotate then
        timerInfo c.systemd.user.timers.caelestia-wallpaper-rotate
      else
        null;
  };
  tmpfiles = c.systemd.user.tmpfiles.users.w47nut.rules;
  unfree = c.nixpkgs.config.allowUnfree;
  insecureExceptions = c.nixpkgs.config.permittedInsecurePackages or [ ];
  programs = {
    inherit (c.programs.zsh)
      enable
      enableCompletion
      enableBashCompletion
      histSize
      promptInit
      ;
    neovim = c.programs.neovim.enable;
    starship = c.programs.starship.enable;
    direnv = c.programs.direnv.enable;
    nixDirenv = c.programs.direnv.nix-direnv.enable;
    thunar = c.programs.thunar.enable;
    greeterHome = c.programs.dms-greeter.configHome;
    greeterCompositor = c.programs.dms-greeter.compositor.name;
  };
  account = {
    inherit (c.users.users.w47nut) isNormalUser description home;
    shell = c.users.users.w47nut.shell.name;
  };
  security = {
    inherit (c.security.apparmor) enable policies;
    audit = { inherit (c.security.audit) enable rules; };
    auditd = c.security.auditd.enable;
    polkit = c.security.polkit.enable;
    rtkit = c.security.rtkit.enable;
    ssh = {
      inherit (c.services.openssh) openFirewall ports;
      inherit (c.services.openssh.settings)
        PasswordAuthentication
        KbdInteractiveAuthentication
        PermitRootLogin
        ;
    };
  };
  locale = {
    inherit (c.i18n) defaultLocale extraLocaleSettings;
    inherit (c.time) timeZone;
  };
  printing = c.services.printing.enable;
  bluetooth = c.hardware.bluetooth.settings;
  development = {
    inherit (c.nix.settings) experimental-features;
    cuda = c.nixpkgs.config.cudaSupport or false;
  };
  niriConfig =
    if c.system.build ? workstation-niri-config then
      c.system.build.workstation-niri-config.text
    else
      builtins.replaceStrings
        [ ''spawn "brave"'' ]
        [ ''spawn "${c.environment.sessionVariables.BROWSER}"'' ]
        (builtins.readFile (source + "/dotfiles/niri/config.kdl"));
  assertions = map (a: a.message) (builtins.filter (a: !a.assertion) c.assertions);
}
