{ config, pkgs, ... }:
{
     # Enable Bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      experimental = true; # show battery


      # https://www.reddit.com/r/NixOS/comments/1ch5d2p/comment/lkbabax/
      # for pairing bluetooth controller
      Privacy = "device";
      JustWorksRepairing = "always";
      Class = "0x000100";
      FastConnectable = true;
    };
  };
  hardware.uinput.enable = true;
  hardware.xpadneo.enable = true; 

  boot = {
    extraModprobeConfig = ''
      options bluetooth disable_ertm=1
    '';
  };
}