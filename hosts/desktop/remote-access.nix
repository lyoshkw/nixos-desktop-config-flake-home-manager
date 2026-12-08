{
  config,
  lib,
  pkgs,
  ...
}:

let
  # On remplace le mot de passe par le placeholder sops ; le fichier TOML
  # final est rendu à l'activation dans /run/secrets/rendered/.
  rkvmSettings = config.services.rkvm.server.settings // {
    password = config.sops.placeholder."rkvm-password";
  };

  rkvmConfig = (pkgs.formats.toml { }).generate "rkvm-server.toml" rkvmSettings;
in
{
  #--- rkvm : desktop = serveur (le ThinkPad est client) ---
  services.rkvm.server = {
    enable = true;
    settings = {
      listen = "192.168.0.47:5258";
      switch-keys = [
        "left-alt"
        "left-ctrl"
      ];
      certificate = "/etc/rkvm/certificate.pem";
      key = "/etc/rkvm/key.pem";
      # Valeur factice : remplacée à l'exécution par le secret sops.
      password = "placeholder";
    };
  };

  # Le mot de passe vient de secrets/rkvm.yaml (chiffré avec sops-nix).
  sops.secrets."rkvm-password" = { };

  sops.templates."rkvm-server.toml" = {
    content = builtins.readFile rkvmConfig;
    owner = "root";
    mode = "0400";
    restartUnits = [ "rkvm-server.service" ];
  };

  systemd.services.rkvm-server.serviceConfig.ExecStart =
    lib.mkForce "${config.services.rkvm.package}/bin/rkvm-server ${
      config.sops.templates."rkvm-server.toml".path
    }";

  #--- sshfs : montage réciproque du /home du ThinkPad  ---
  programs.fuse.userAllowOther = true;

  fileSystems."/mnt/thinkpad" = {
    device = "lain@192.168.0.43:/home/lain";
    fsType = "fuse.sshfs";

    options = [
      "_netdev"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=600"

      "IdentityFile=/home/lain/.ssh/id_mount_thinkpad"
      "StrictHostKeyChecking=accept-new"

      "allow_other"
      "reconnect"
    ];
  };
}
