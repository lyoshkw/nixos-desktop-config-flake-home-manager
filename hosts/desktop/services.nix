{ pkgs, ... }:

{
  programs = {
    fish.enable = true;

    mtr.enable = true;

    mango = {
      enable = true;
      addLoginEntry = true;
    };

    nh = {
      enable = true;

      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };

      flake = "/etc/nixos";
    };
  };

  # Profil Tailscale réutilisable (voir modules/tailscale.nix).
  my.tailscale = {
    enable = true;
    operator = "lain";
    useRoutingFeatures = "client";
    acceptRoutes = true;
    acceptDns = true;
    # Automatisation complète (optionnel) : décommenter après avoir créé le secret sops.
    # authKeyFile = config.sops.secrets."tailscale-authkey".path;
  };

  services = {
    lact.enable = true;

    gvfs.enable = true;

    avahi.enable = true;

    restic.backups.hdd = {
      user = "root";

      repository = "/home/lain/HDD500Go/Backups/Restic-Fsociety";
      passwordFile = "/root/.config/restic/hdd500go-password";
      initialize = true;

      # Sauvegarder la configuration NixOS
      paths = [
        "/etc/nixos"
        "/home/lain"
      ];

      # Exclusions par défaut
      exclude = [
        "/var/cache"
        "/home/*/.cache"
        ".git"
        "/home/lain/.local/share/Trash"
        "/home/lain/.local/share/Steam"
        "/home/lain/.steam"

        # Autres volumes montés /home/lain.
        "/home/lain/HDD500Go"
        "/home/lain/SSDKING"
        "/home/lain/SSD230Go"
        "/home/lain/SSD1To"
      ];

      extraBackupArgs = [
        "--one-file-system"
        "--exclude-caches"
      ];

      backupPrepareCommand = ''
        set -eu

        if ! ${pkgs.util-linux}/bin/mountpoint -q /home/lain/HDD500Go; then
          echo "Erreur : HDD500Go n'est pas monté. Sauvegarde annulée." >&2
          exit 1
        fi

        label="$(${pkgs.util-linux}/bin/findmnt -n -o LABEL --target /home/lain/HDD500Go)"

        if [ "$label" != "HDD500Go" ]; then
          echo "Erreur : le volume monté n'est pas HDD500Go. Sauvegarde annulée." >&2
          exit 1
        fi

        ${pkgs.coreutils}/bin/install -d -m 0700 \
          /home/lain/HDD500Go/Backups/Restic-Fsociety
      '';

      # Sauvegarde quotidienne
      timerConfig = {
        OnCalendar = "daily";
        Persistent = true;
      };

      # Conserver plusieurs points de restauration.
      pruneOpts = [
        "--keep-daily 7"
        "--keep-weekly 4"
        "--keep-monthly 6"
      ];
    };
  };

  hardware.i2c.enable = true;

  security.pam.services.swaylock = { };
}
