{ ... }:

{
  imports = [ ../../modules/networking.nix ];

  networking = {
    hostName = "LainPad";

    # Pas de port rkvm serveur sur le ThinkPad (c'est le client).
  };
}
