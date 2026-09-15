{ config, pkgs, ... }:

{
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    # ==============================
    # Gaming
    # ==============================

    lutris
    mangohud
    protontricks
    goverlay

    # ==============================
    # Émulation Nintendo
    # ==============================

    dolphin-emu    # GameCube / Wii
    azahar         # Nintendo 3DS
    melonds        # Nintendo DS
    eden           # Nintedo Switch 

    # ==============================
    # Émulation Sony
    # ==============================

    pcsx2           # PlayStation 2
    ppsspp          # PSP
    rpcs3           # PlayStation 3

    # ==============================
    # Émulation rétro / multi-systèmes
    # ==============================

    retroarch
    mame
    flycast         # Dreamcast
  ];
}