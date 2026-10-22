{ config, pkgs, ... }:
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
      password = "Ashww7722"; # TODO: migrer vers sops-nix/agenix (même remarque que côté ThinkPad)
    };
  };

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
