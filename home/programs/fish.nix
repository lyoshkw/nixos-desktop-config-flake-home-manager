{ ... }:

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


      
      
      dolphin = {
        description = "Dolphin avec le thème KDE correct";
        body = ''
          env QT_QPA_PLATFORMTHEME=kde dolphin $argv
        '';
      };



      nrs = {
        description = "Rebuild NixOS";
        body = "nh os switch /etc/nixos#desktop";
      };

      "nrs-update" = {
        description = "Update flake et rebuild NixOS";
        body = "nh os switch --update /etc/nixos#desktop";
      };

      "nrs-clean" = {
        description = "Nettoyer les générations Nix";
        body = "nh clean all";
      };

      "nrs-test" = {
        description = "Tester NixOS";
        body = "nh os test /etc/nixos#desktop";
      };

      "nrs-boot" = {
        description = "Préparer la prochaine génération NixOS";
        body = "nh os boot /etc/nixos#desktop";
      };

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