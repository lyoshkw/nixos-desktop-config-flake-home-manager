{ config, pkgs, ... }:

{
  programs.fish.enable = true;

  services.lact.enable = true;

  programs.mtr.enable = true;

  security.pam.services.swaylock = { };

  programs.mango = {
    enable = true;
    addLoginEntry = true;
  };

  programs.nh = {
    enable = true;

    clean = {
      enable = true;
      extraArgs = "--keep-since 4d --keep 3";
    };

    flake = "/etc/nixos";
  };

  services.restic.backups.hdd = {
    user = "root";

    repository = "/home/lain/HDD500Go/Backups/Restic-Fsociety";
    passwordFile = "/root/.config/restic/hdd500go-password";
    initialize = true;

    # Sauvegarder la configuration NixOS et le contenu
    # du dossier personnel situé sur le système principal.
    paths = [
      "/etc/nixos"
      "/home/lain"
    ];

    # Exclusions par défaut et données faciles à recréer.
    exclude = [
      "/var/cache"
      "/home/*/.cache"
      ".git"
      "/home/lain/.local/share/Trash"
      "/home/lain/.local/share/Steam"
      "/home/lain/.steam"

      # Autres volumes montés sous /home/lain.
      "/home/lain/HDD500Go"
      "/home/lain/SSDKING"
      "/home/lain/SSD230Go"
      "/home/lain/SSD1To"
    ];

    # Ne jamais parcourir les autres systèmes de fichiers.
    extraBackupArgs = [
      "--one-file-system"
      "--exclude-caches"
    ];

    # Vérifier le bon volume avant toute initialisation
    # ou sauvegarde, puis créer le répertoire du dépôt.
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

    # Sauvegarde quotidienne, même après un arrêt à l'heure prévue.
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
}
