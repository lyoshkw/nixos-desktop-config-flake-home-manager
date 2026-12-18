{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.gaming;
in
{
  options.my.gaming = {
    emulators = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Installer les émulateurs (Dolphin, Cemu, melonDS, Eden…) et PrismLauncher.";
      };
    };

    wine = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Installer Wine et Winetricks (inutile si les jeux passent par Proton/Heroic).";
      };
    };
  };

  config = {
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

    environment.systemPackages =
      with pkgs;
      [
        # Gaming
        heroic
        mangohud
        protontricks
        protonplus
      ]
      ++ lib.optionals cfg.emulators.enable [
        # Émulation Nintendo
        dolphin-emu
        cemu
        azahar
        melonds
        eden
        dusklight

        # Jeux
        prismlauncher
      ]
      ++ lib.optionals cfg.wine.enable [
        wineWow64Packages.full
        winetricks
      ];
  };
}
