{ config, pkgs, ... }:

{
  programs.fish.enable = true;
  services.lact.enable = true;
}