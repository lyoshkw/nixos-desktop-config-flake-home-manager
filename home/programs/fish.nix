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

      # Emplacement unique de la configuration flake : le dépôt vit dans
      # /etc/nixos sur toutes les machines.
      __nixos_ref = {
        description = "Référence flake de l'hôte courant";
        body = ''
          if not test -f /etc/nixos/flake.nix
            echo "flake introuvable : /etc/nixos" >&2
            return 1
          end
          echo "path:/etc/nixos#${hostAttr}"
        '';
      };

      nrs = {
        description = "Rebuild NixOS (switch par défaut, sous-commande optionnelle)";
        body = ''
          # nrs [switch|boot|test|build|dry-activate] [options nh...]
          set -l sub switch

          if test (count $argv) -gt 0
            switch $argv[1]
              case switch boot test build dry-activate
                set sub $argv[1]
                set argv $argv[2..-1]
            end
          end

          set -l ref (__nixos_ref); or return 1
          echo "nrs $sub → $ref" >&2
          nh os $sub $argv $ref
        '';
      };

      "nrs-update" = {
        description = "Update flake et rebuild NixOS";
        body = "nrs --update";
      };

      "nrs-clean" = {
        description = "Nettoyer les générations Nix";
        body = "nh clean all";
      };

      "nrs-test" = {
        description = "Tester NixOS";
        body = "nrs test";
      };

      "nrs-boot" = {
        description = "Préparer la prochaine génération NixOS";
        body = "nrs boot";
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
