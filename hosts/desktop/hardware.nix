{ config, pkgs, ... }:

{
  services.printing.enable = false;

  hardware.enableRedistributableFirmware = true;
}
