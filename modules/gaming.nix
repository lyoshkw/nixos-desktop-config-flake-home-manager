{ pkgs, ... }:

{
  # Règles udev/permissions Valve (Steam Controller, accessoires Steam Link).
  # Les manettes Xbox passent par xpadneo, mais cela évite des soucis avec
  # les autres périphériques Steam.
  hardware.steam-hardware.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = false;
  };

  programs.steam.gamescopeSession.enable = true;

  environment.systemPackages = with pkgs; [
    # Gaming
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
    dusklight

    # Jeux
    prismlauncher

    # Wine

    wineWow64Packages.full
    winetricks
  ];
}
