{
  config,
  lib,
  pkgs,
  ...
}:

let
  # `nixos-rebuild` bascule le profil système AVANT d'exécuter ces checks.
  # Si un check échoue, on remet donc le profil sur la génération précédente
  # pour qu'un reboot ne parte pas sur la mauvaise configuration.
  rollbackProfile = ''
    if [ "$(${pkgs.coreutils}/bin/readlink -f /nix/var/nix/profiles/system)" = "$incoming" ]; then
      echo "Restauration du profil système sur la génération précédente..." >&2
      ${config.nix.package}/bin/nix-env --profile /nix/var/nix/profiles/system --rollback || true
    fi
  '';
in
{
  # Garde-fous anti-déploiement accidentel. `nixos-rebuild` bascule le profil
  # système avant d'exécuter `switch-to-configuration` : ces checks ne peuvent
  # donc pas empêcher ce basculement, mais `rollbackProfile` le défait en cas
  # d'échec, avant que le bootloader ou l'activation ne soient touchés.
  system.preSwitchChecks = {
    # Empêche d'installer le profil ThinkPad sur le desktop (ou autre machine).
    thinkpad-hardware = ''
      incoming="''${1-}"
      vendor="$(${pkgs.coreutils}/bin/cat /sys/class/dmi/id/sys_vendor 2>/dev/null || true)"
      if [ "$vendor" != "LENOVO" ]; then
        echo "Refus : cette configuration est destinée au ThinkPad T490" >&2
        echo "        (machine actuelle : $vendor)." >&2
        echo "        Sur le desktop, utilise : --flake /etc/nixos#desktop" >&2
        ${rollbackProfile}
        exit 1
      fi
    '';

    # Empêche d'installer une configuration avec les UUID factices.
    thinkpad-filesystems = ''
      incoming="''${1-}"
      root=${lib.escapeShellArg config.fileSystems."/".device}
      boot=${lib.escapeShellArg config.fileSystems."/boot".device}
      for dev in "$root" "$boot"; do
        if [ ! -e "$dev" ]; then
          echo "Refus : périphérique introuvable : $dev" >&2
          echo "        Vérifie les UUID dans hosts/thinkpad-t490/hardware-configuration.nix" >&2
          echo "        et que le disque interne du ThinkPad est bien présent." >&2
          ${rollbackProfile}
          exit 1
        fi
      done
    '';
  };

  # Pas de sauvegarde restic HDD (spécifique au desktop).
}
