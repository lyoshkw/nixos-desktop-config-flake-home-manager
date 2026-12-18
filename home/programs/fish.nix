{
  lib,
  hostAttr,
  ...
}:

{
  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      fastfetch

      set_color d4758c
      set_color normal

      set -U fish_greeting ""
    '';

    shellInit = ''
      fish_add_path /usr/local/bin
      fish_add_path ~/.local/bin
    '';

    functions = {
      "nvidia-smi" = ''
        set -l patched (readlink -f /run/current-system/sw/bin/nvidia-smi)

        if not test -x "$patched"
          echo "nvidia-smi introuvable" >&2
          return 127
        end

        set -l package (dirname (dirname "$patched"))
        set -l original "$package/origBin/nvidia-smi"

        if not test -x "$original"
          echo "Binaire NVIDIA original introuvable" >&2
          return 127
        end

        set -l loader (patchelf --print-interpreter "$patched")
        set -l rpath (patchelf --print-rpath "$patched")

        env -u LD_LIBRARY_PATH -u LD_PRELOAD \
          "$loader" --library-path "$rpath" "$original" $argv
      '';

      fastfetch = {
        description = "Fastfetch avec les couleurs Matugen";
        body = ''
          set -l colors_file "$HOME/.config/fastfetch/matugen-colors.jsonc"

          if test -f "$colors_file"
            set -l colors (python3 -c '
          import json, sys
          try:
              with open(sys.argv[1], encoding="utf-8") as f:
                  c = json.load(f)["display"]["color"]
              for k in ("keys", "title", "output", "separator"):
                  print(c[k])
          except Exception:
              sys.exit(1)
          ' "$colors_file")

            if test $status -eq 0; and test (count $colors) -eq 4
              command fastfetch \
                --color-keys "$colors[1]" \
                --color-title "$colors[2]" \
                --color-output "$colors[3]" \
                --color-separator "$colors[4]" \
                $argv
              return
            end
          end

          command fastfetch $argv
        '';
      };

      # Sélection de la configuration flake d'après le nom d'hôte :
      # Fsociety = desktop, Copland-OS = ThinkPad (LainPad = ancien nom).
      # La casse est ignorée.
      __nixos_attr = {
        description = "Attribut flake de l'hôte courant";
        body = ''
          switch (string lower -- (hostname -s))
            case fsociety
              echo desktop
            case copland-os lainpad
              echo thinkpad-t490
            case '*'
              echo "Hôte inconnu : "(hostname -s) >&2
              return 1
          end
        '';
      };

      # Une seule copie du dépôt par hôte : les deux checkouts divergent, on ne
      # veut pas reconstruire celui de l'autre machine.
      __nixos_flake = {
        description = "Dossier de la config flake de l'hôte courant";
        body = ''
          switch (__nixos_attr)
            case desktop
              echo /etc/nixos
            case thinkpad-t490
              if test -f $HOME/nixos-thinkpad/flake.nix
                echo $HOME/nixos-thinkpad
              else
                echo /etc/nixos
              end
            case '*'
              return 1
          end
        '';
      };

      # Référence complète « path:<dossier>#<attribut> », validée avant usage.
      __nixos_ref = {
        description = "Référence flake de l'hôte courant";
        body = ''
          set -l attr (__nixos_attr)
          test -n "$attr"; or return 1
          set -l flake (__nixos_flake)
          test -n "$flake"; or return 1
          if not test -f $flake/flake.nix
            echo "flake introuvable : $flake" >&2
            return 1
          end
          echo "path:$flake#$attr"
        '';
      };

      nrs = {
        description = "Rebuild NixOS";
        body = ''
          set -l ref (__nixos_ref); or return 1
          echo "nrs → $ref" >&2
          nh os switch $ref
        '';
      };

      "nrs-update" = {
        description = "Update flake et rebuild NixOS";
        body = ''
          set -l ref (__nixos_ref); or return 1
          echo "nrs-update → $ref" >&2
          nh os switch --update $ref
        '';
      };

      "nrs-clean" = {
        description = "Nettoyer les générations Nix";
        body = "nh clean all";
      };

      "nrs-test" = {
        description = "Tester NixOS";
        body = ''
          set -l ref (__nixos_ref); or return 1
          echo "nrs-test → $ref" >&2
          nh os test $ref
        '';
      };

      "nrs-boot" = {
        description = "Préparer la prochaine génération NixOS";
        body = ''
          set -l ref (__nixos_ref); or return 1
          echo "nrs-boot → $ref" >&2
          nh os boot $ref
        '';
      };
    }
    # Commandes propres au ThinkPad (client rkvm, portable).
    // lib.optionalAttrs (hostAttr == "thinkpad-t490") {
      "rkvm-start" = {
        description = "launch rkvm";
        body = "sudo systemctl start rkvm-client.service";
      };

      "rkvm-stop" = {
        description = "stop rkvm";
        body = "sudo systemctl stop rkvm-client.service";
      };
    };
  };
}
