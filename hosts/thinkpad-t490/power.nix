{ pkgs, ... }:

{
  # Laptop : gestion d'énergie adaptée (batterie).
  services.power-profiles-daemon.enable = true;

  # Règle udev de brightnessctl : permet à lain de régler la luminosité
  # sans root (bloc backlight de mangobar, touches de luminosité).
  services.udev.packages = [ pkgs.brightnessctl ];

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };
}
