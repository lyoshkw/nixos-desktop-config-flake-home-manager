{ config, lib, pkgs, ... }:

{
  services.xserver.enable = true;

  services.flatpak.enable = true;

  xdg.portal.config.mango."org.freedesktop.impl.portal.Inhibit" =
    lib.mkForce [ "none" ];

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
