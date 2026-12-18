{ pkgs, ... }:

{
  # Clavier physique AZERTY : disposition française en session et console.
  my.keyboard = {
    layout = "fr";
    consoleKeyMap = "fr";
  };

  # Groupe video : accès à la luminosité de l'écran (bloc mangobar, F5/F6).
  users.users.lain.extraGroups = [ "video" ];

  # Règles udev de brightnessctl : rend /sys/class/backlight/*/brightness
  # accessible en écriture au groupe video (nécessaire pour le bloc
  # luminosité de mangobar et les touches F5/F6).
  services.udev.packages = [ pkgs.brightnessctl ];

  # ly affiche l'écran de login ; la session MangoWC reste proposée par défaut.
  # Le reste de la session (ly, xkb, portail, mango, hm) vient de
  # modules/desktop.nix et modules/services.nix, comme sur le desktop.
  services.displayManager = {
    defaultSession = "mango";
  };
}
