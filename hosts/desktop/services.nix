{ config, pkgs, ... }:

{
  programs.fish.enable = true;
  services.lact.enable = true;

  programs.firefox = {
    enable = true;
    package = pkgs.librewolf;
    nativeMessagingHosts.packages = [ pkgs.firefoxpwa ];
  };
}