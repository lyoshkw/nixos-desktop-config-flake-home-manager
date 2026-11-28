{ config, pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  programs.steam.gamescopeSession.enable = true;

  environment.systemPackages = with pkgs; [
    # Gaming
    lutris
    heroic
    mangohud
    protontricks
    gamescope
    protonplus

    # Émulation Nintendo
    dolphin-emu
    cemu
    azahar
    melonds
    eden

    # Jeux
    prismlauncher

    # Wine

    wineWow64Packages.full
    winetricks
  ];
}
