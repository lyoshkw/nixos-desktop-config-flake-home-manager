{ config, pkgs, ... }:

{
  imports = [
    ../../modules/sddm.nix
  ];

  services.xserver.enable = true;

  services.desktopManager.plasma6.enable = true;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    kate
    okular
    konsole
    akonadi
    gwenview
    elisa
    khelpcenter
    kinfocenter
    discover
  ];

  environment.systemPackages = with pkgs.kdePackages; [
    kio-extras
    kio-fuse
  ];

  services.flatpak.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  console.keyMap = "us";
}
