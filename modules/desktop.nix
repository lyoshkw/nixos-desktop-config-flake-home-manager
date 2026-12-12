{
  config,
  lib,
  pkgs,
  ...
}:

{
  services = {
    displayManager.ly.enable = true;

    xserver = {
      enable = true;

      xkb = {
        layout = config.my.keyboard.layout;
        variant = "";
      };
    };

    flatpak.enable = true;
  };

  # `xdg-desktop-portal-gtk` implémente Inhibit (le backend wlr non) ;
  # `"none"` n'est pas un backend valide et casse la résolution du portail.
  xdg.portal.config.mango."org.freedesktop.impl.portal.Inhibit" = lib.mkForce [ "gtk" ];

  systemd.user.services.xdg-desktop-portal-wlr = {
    path = with pkgs; [
      slurp
      rofi
    ];
    environment.XDPW_PERSIST_MODE = "transient";
  };

  console.keyMap = config.my.keyboard.consoleKeyMap;
}
