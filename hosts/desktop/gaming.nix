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
    osu-lazer

    # Wine
    wineWow64Packages.stable
    winetricks
  ];
}
