{
  ...
}:

{
  # Écran de connexion ly, puis MangoWC (pas d'autologin).
  # Le reste de la session (ly, portail, mango, hm) vient de
  # modules/desktop.nix et modules/services.nix, comme sur le desktop.
  # Clavier physique AZERTY : disposition française en session et console.
  my.keyboard = {
    layout = "fr";
    consoleKeyMap = "fr";
  };

  services.displayManager = {
    defaultSession = "mango";

    # Autologin désactivé : on garde l'écran de connexion de ly.
    autoLogin.enable = false;
  };
}
