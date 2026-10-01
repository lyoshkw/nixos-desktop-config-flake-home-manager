{ config, pkgs, ... }:

{
  programs.fish.enable = true;

  services.lact.enable = true;

  programs.nh = {
    enable = true;

    clean = {
      enable = true;
      extraArgs = "--keep-since 4d --keep 3";
    };

    flake = "/etc/nixos";
  };
}