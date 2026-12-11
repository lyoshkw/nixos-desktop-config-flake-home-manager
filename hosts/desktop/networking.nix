{ ... }:

{
  imports = [ ../../modules/networking.nix ];

  networking = {
    hostName = "Fsociety";

    firewall.allowedTCPPorts = [
      5258
    ];
  };
}
