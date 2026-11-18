{ config, lib, pkgs, ... }:

{
  services.xserver.enable = true;

  services.flatpak.enable = true;

  xdg.portal.config.mango."org.freedesktop.impl.portal.Inhibit" =
    lib.mkForce [ "none" ];

  xdg.portal.wlr.settings.screencast = {
    chooser_type = "dmenu";
    chooser_cmd = "${pkgs.rofi}/bin/rofi -dmenu -config /home/lain/.config/rofi/dmenu.rasi -i -no-custom -p \"Partager écran\"";
  };

  systemd.user.services.xdg-desktop-portal-wlr = {
    path = with pkgs; [ slurp rofi ];
    environment.XDPW_PERSIST_MODE = "transient";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  console.keyMap = "us";
}
