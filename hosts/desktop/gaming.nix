{ config, pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };


  environment.systemPackages = with pkgs; [
    # ==============================
    # Gaming
    # ==============================

    lutris
    mangohud
    protontricks
    goverlay
    gamescope
    protonplus 

    # ==============================
    # Émulation Nintendo
    # ==============================

    dolphin-emu    # GameCube / Wii
    cemu           # Wii U
    azahar         # Nintendo 3DS
    melonds        # Nintendo DS
    eden           # Nintedo Switch 
  ];
}