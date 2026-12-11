{ ... }:

{
  # Desktop branché en permanence : on désactive power-profiles-daemon
  # (profil performance géré via gamemode).
  services.power-profiles-daemon.enable = false;
}
