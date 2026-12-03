{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.features.steam;
in
{
  options.features.steam.openLanPorts = lib.mkEnableOption "Steam Remote Play, local game transfers and dedicated server ports";

  config = {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = cfg.openLanPorts;
      localNetworkGameTransfers.openFirewall = cfg.openLanPorts;
      dedicatedServer.openFirewall = cfg.openLanPorts;
      gamescopeSession.enable = true;
    };

    programs.gamemode = {
      enable = true;
      settings.custom = {
        start = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set performance";
        end = "${pkgs.power-profiles-daemon}/bin/powerprofilesctl set balanced";
      };
    };

    environment.systemPackages = with pkgs; [
      mangohud
      protonup-qt
    ];
  };
}
