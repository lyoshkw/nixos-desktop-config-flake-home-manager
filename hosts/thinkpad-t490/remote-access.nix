{
  config,
  lib,
  pkgs,
  ...
}:

let
  # rkvm : ThinkPad = client (le desktop est serveur).
  # Même schéma sops que le desktop : le mot de passe n'est jamais en clair.
  rkvmSettings = config.services.rkvm.client.settings // {
    password = config.sops.placeholder."rkvm-password";
  };

  rkvmConfig = (pkgs.formats.toml { }).generate "rkvm-client.toml" rkvmSettings;
in
{
  # rkvm-client crée des périphériques d'entrée virtuels via /dev/uinput.
  hardware.uinput.enable = true;

  services.rkvm.client = {
    enable = true;
    settings = {
      # Desktop serveur rkvm (Fsociety).
      server = "192.168.0.47:5258";
      certificate = "/etc/rkvm/certificate.pem";
      # Valeur factice : remplacée à l'exécution par le secret sops.
      password = "placeholder";
    };
  };

  # Le secret est déclaré une seule fois dans modules/sops.nix.
  sops.templates."rkvm-client.toml" = {
    content = builtins.readFile rkvmConfig;
    owner = "root";
    mode = "0400";
    restartUnits = [ "rkvm-client.service" ];
  };

  # rkvm-client quitte avec une erreur si le serveur du desktop est
  # injoignable. On le relance dans une boucle : l'unité reste active, donc
  # `nrs` n'échoue plus à l'activation quand le desktop est éteint.
  systemd.services.rkvm-client.serviceConfig.ExecStart =
    lib.mkForce (pkgs.writeShellScript "rkvm-client-loop" ''
      while true; do
        ${config.services.rkvm.package}/bin/rkvm-client ${
          config.sops.templates."rkvm-client.toml".path
        } || true
        sleep 30
      done
    '');

  #--- sshfs : montage du /home du desktop sur /mnt/desktop ---
  # `noauto` + automount : le montage n'est tenté qu'à l'accès et ne bloque
  # jamais le boot. La clé /home/lain/.ssh/id_mount_desktop doit exister.
  programs.fuse.userAllowOther = true;

  fileSystems."/mnt/desktop" = {
    device = "lain@192.168.0.47:/home/lain";
    fsType = "fuse.sshfs";

    options = [
      "_netdev"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=600"

      "IdentityFile=/home/lain/.ssh/id_mount_desktop"
      "StrictHostKeyChecking=accept-new"

      "allow_other"
      "reconnect"
    ];
  };
}
