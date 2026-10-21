{ config, pkgs, ... }:

{
  services.xserver.enable = true;

  services.flatpak.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  console.keyMap = "us";
}
