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
  services.rkvm.client = {
    enable = true;
    settings = {
      # TODO : IP/port du desktop serveur rkvm.
      server = "192.168.0.47:5258";
      certificate = "/etc/rkvm/certificate.pem";
      # Valeur factice : remplacée à l'exécution par le secret sops.
      password = "placeholder";
    };
  };

  # Le mot de passe vient de secrets/rkvm.yaml (chiffré avec sops-nix).
  sops.secrets."rkvm-password" = { };

  sops.templates."rkvm-client.toml" = {
    content = builtins.readFile rkvmConfig;
    owner = "root";
    mode = "0400";
    restartUnits = [ "rkvm-client.service" ];
  };

  systemd.services.rkvm-client.serviceConfig.ExecStart =
    lib.mkForce "${config.services.rkvm.package}/bin/rkvm-client ${
      config.sops.templates."rkvm-client.toml".path
    }";

  #--- sshfs : montage réciproque du /home du desktop ---
  # (optionnel ; nécessite la clé SSH correspondante sur le ThinkPad)
  programs.fuse.userAllowOther = true;

  # TODO : décommenter et ajuster l'IP/clé si montage du desktop souhaité.
  # fileSystems."/mnt/desktop" = {
  #   device = "lain@192.168.0.47:/home/lain";
  #   fsType = "fuse.sshfs";
  #   options = [
  #     "_netdev"
  #     "noauto"
  #     "x-systemd.automount"
  #     "x-systemd.idle-timeout=600"
  #     "IdentityFile=/home/lain/.ssh/id_mount_desktop"
  #     "StrictHostKeyChecking=accept-new"
  #     "allow_other"
  #     "reconnect"
  #   ];
  # };
}
