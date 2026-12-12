{
  ...
}:

{
  # Démarrage direct dans MangoWC : ly + autologin, sans passer par un TTY.
  # Le reste de la session (ly, portail, mango, hm) vient de
  # modules/desktop.nix et modules/services.nix, comme sur le desktop.
  # Clavier physique AZERTY : disposition française en session et console.
  my.keyboard = {
    layout = "fr";
    consoleKeyMap = "fr";
  };

  services.displayManager = {
    defaultSession = "mango";

    autoLogin = {
      enable = true;
      user = "lain";
    };
  };
}
