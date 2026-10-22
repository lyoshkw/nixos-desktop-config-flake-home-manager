{ config, pkgs, ... }:

{
  networking.hostName = "Fsociety";

  networking.networkmanager.enable = true;

  networking.networkmanager.wifi.backend = "iwd";

  services.openssh.enable = true;

  networking.firewall = {
    allowedTCPPorts = [
      22
      5258
      3389
      53317
    ];

    allowedTCPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];

    allowedUDPPortRanges = [
      {
        from = 1714;
        to = 1764;
      }
    ];
  };
}
