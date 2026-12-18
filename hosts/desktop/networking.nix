{ ... }:

{
  networking = {
    hostName = "Fsociety";

    firewall.allowedTCPPorts = [
      5258
    ];
  };
}
