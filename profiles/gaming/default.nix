{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.xana.gaming.lutrisPackage = lib.mkPackageOption pkgs "lutris" { };

  config = {
    programs.steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      protontricks.enable = true;
      # No inbound game-streaming or game-server ports without a demonstrated need.
      remotePlay.openFirewall = false;
      dedicatedServer.openFirewall = false;
      localNetworkGameTransfers.openFirewall = false;
    };
    programs.gamemode.enable = true;
    users.users.w47nut.extraGroups = [ "gamemode" ];
    environment.systemPackages = with pkgs; [
      config.xana.gaming.lutrisPackage
      xivlauncher
      mangohud
      winetricks
    ];
  };
}
