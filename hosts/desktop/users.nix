{ config, pkgs, ... }:
{
  programs.fish.enable = true;
  programs.starship.enable = true;

  users.users."lain" = {
    isNormalUser = true;
    description = "Lain";
    extraGroups = [ "networkmanager" "wheel" "uinput" ];
    shell = pkgs.fish;

  };
}