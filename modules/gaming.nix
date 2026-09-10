{ config, pkgs, ... }:
{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    lutris
    mangohud
    protontricks
    goverlay
    cudaPackages.cudatoolkit 
  ];

}
