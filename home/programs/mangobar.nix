{ inputs, pkgs, ... }:

let
  mangobar-patched = pkgs.stdenv.mkDerivation {
    pname = "mangobar";
    version = "0.1.1-hover-fix";
    src = ./../../local/mangobar-patch;

    nativeBuildInputs = with pkgs; [
      meson
      ninja
      pkg-config
      python3
      wayland-scanner
      wayland-protocols
    ];

    buildInputs = with pkgs; [
      cairo
      cjson
      fcft
      gdk-pixbuf
      libpulseaudio
      pango
      pixman
      systemd
      wayland
    ];

    meta.mainProgram = "mangobar";
  };
in
{
  imports = [
    inputs.mangobar.homeManagerModules.default
  ];

  home.packages = with pkgs; [
    bluez
    networkmanagerapplet
    blueman
    pavucontrol
    playerctl
    (writeShellScriptBin "tailscale-menu" ''
      set -euo pipefail

      has() { command -v "$1" >/dev/null 2>&1; }
      notify() {
        if has notify-send; then
          notify-send "Tailscale" "$1"
        else
          printf '%s\n' "$1" >&2
        fi
      }

      ts() { tailscale "$@"; }

      status_line() {
        local backend state ip exit_node
        backend=$(ts status --json 2>/dev/null | ${jq}/bin/jq -r '.BackendState // "unknown"' 2>/dev/null || echo "unknown")
        ip=$(ts ip -4 2>/dev/null | head -n1 || true)
        exit_node=$(ts status --json 2>/dev/null | ${jq}/bin/jq -r '.ExitNodeStatus.Online as $o | .ExitNodeStatus.ID as $id | if ($id // "") == "" then "aucun" elif $o == true then "actif" else "inactif" end' 2>/dev/null || echo "aucun")

        [ -n "$ip" ] || ip="aucune IP"
        printf 'Tailscale: %s | %s | exit node: %s' "$backend" "$ip" "$exit_node"
      }

      choose() {
        local prompt="$1"
        shift
        if has rofi; then
          printf '%s\n' "$@" | rofi -dmenu -i -p "$prompt" -theme ~/.config/rofi/dmenu.rasi
        else
          notify "rofi introuvable"
          return 1
        fi
      }

      action=$(choose "Tailscale" \
        "$(status_line)" \
        "Connecter (tailscale up)" \
        "Déconnecter (tailscale down)" \
        "Activer/Désactiver exit node" \
        "Ouvrir l'admin web" \
        "Copier l'IP" \
        "Ouvrir le tray" \
        "Redémarrer le daemon")

      case "$action" in
        "Connecter (tailscale up)")
          ts up --operator=lain --accept-routes=true --accept-dns=true
          notify "Connecté"
          ;;
        "Déconnecter (tailscale down)")
          ts down
          notify "Déconnecté"
          ;;
        "Activer/Désactiver exit node")
          current=$(ts status --json 2>/dev/null | ${jq}/bin/jq -r '.ExitNodeStatus.ID // ""' 2>/dev/null || echo "")
          if [ -n "$current" ]; then
            ts set --exit-node=
            notify "Exit node désactivé"
          else
            node=$(ts exit-node list 2>/dev/null | awk 'NR>1 && $1 != "" {print $2}' | choose "Exit node")
            if [ -n "$node" ]; then
              ts set --exit-node="$node"
              notify "Exit node: $node"
            fi
          fi
          ;;
        "Ouvrir l'admin web")
          ${xdg-utils}/bin/xdg-open "https://login.tailscale.com/admin/machines" >/dev/null 2>&1 &
          ;;
        "Copier l'IP")
          ip=$(ts ip -4 2>/dev/null | head -n1 || true)
          if [ -n "$ip" ]; then
            printf '%s' "$ip" | ${wl-clipboard}/bin/wl-copy
            notify "IP copiée: $ip"
          else
            notify "Aucune IP Tailscale"
          fi
          ;;
        "Ouvrir le tray")
          pkill -x tailscale-systray >/dev/null 2>&1 || true
          tailscale systray >/dev/null 2>&1 &
          ;;
        "Redémarrer le daemon")
          pkexec systemctl restart tailscaled
          notify "tailscaled redémarré"
          ;;
        ""|"Tailscale:"*)
          exit 0
          ;;
        *)
          notify "Action inconnue"
          ;;
      esac
    '')
  ];

  services.mangobar = {
    enable = true;
    package = mangobar-patched;
    systemdTarget = "mango-session.target";

    settings = {
      layer = "top";
      height = 30;
      "buffer-scale" = 1;

      "modules-left" = [ "workspaces" ];

      "modules-center" = [ ];

      "modules-right" = [
        "custom/player"
        "pulseaudio"
        "backlight"
        "battery"
        "custom/bluetooth"
        "network"
        "custom/tailscale"
        "custom/kdeconnect"
        "tray"
        "clock#date"
        "clock#time"
      ];

      workspaces = {
        "hide-empty" = false;
        "overview-label" = "OVERVIEW";
        "on-click" = "activate";
        "on-click-right" = "toggle";
      };

      network = {
        format = "{icon}";
        "format-wifi" = "{icon}";
        "format-disconnected" = "{icon}";
        "on-click" =
          "env XDG_CONFIG_HOME=/home/lain/.config/gtk-matugen-apps GTK_THEME=Breeze-Dark-Matugen nm-connection-editor";
      };

      "custom/bluetooth" = {
        exec = "bash -lc 'bluetoothctl show | grep -q \"Powered: yes\" && printf \"󰂯\" || printf \"󰂲\"'";
        interval = 5;
        format = "{}";
        "on-click" =
          "env XDG_CONFIG_HOME=/home/lain/.config/gtk-matugen-apps GTK_THEME=Breeze-Dark-Matugen blueman-manager";
      };

      # Lecteur multimédia
      "custom/player" = {
        exec = "playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null || printf 'Aucun média'";
        interval = 2;
        format = "{}";
        "on-click" = "playerctl play-pause";
        "on-click-right" = "playerctl next";
        "on-click-middle" = "playerctl previous";
      };

      # KDE Connect
      "custom/tailscale" = {
        exec = ''
          bash -lc '
            if ! command -v tailscale >/dev/null 2>&1; then printf "󰖂 off"; exit 0; fi
            state=$(tailscale status --json 2>/dev/null | ${pkgs.jq}/bin/jq -r ".BackendState // \"unknown\"" 2>/dev/null || echo unknown)
            case "$state" in
              Running) printf "󰖂 ts" ;;
              Stopped) printf "󰖂 off" ;;
              NeedsLogin|NoState) printf "󰖂 login" ;;
              *) printf "󰖂 ?" ;;
            esac
          '
        '';
        interval = 10;
        format = "{}";
        "on-click" = "tailscale-menu";
        "on-click-right" = "pkill -x tailscale-systray || tailscale systray";
      };

      "custom/kdeconnect" = {
        exec = "printf '󰄡'";
        interval = 60;
        format = "{}";
        "on-click" = "kdeconnect-app";
      };

      "pulseaudio" = {
        format = "{icon} {volume}%";
        format-muted = " {volume}%";
        icons = [
          ""
          ""
          ""
          ""
          ""
          ""
          ""
          ""
        ];
        icon-bluetooth = "󰂯";
        scroll-step = 5;
        max-volume = 150;
      };

      "backlight" = {
        format = "{icon} {percent}%";
        icons = [
          "󰃚"
          "󰃛"
          "󰃜"
          "󰃝"
          "󰃞"
          "󰃟"
        ];
        on-click = "${pkgs.brightnessctl}/bin/brightnessctl set 50%";
        on-scroll-up = "${pkgs.brightnessctl}/bin/brightnessctl set +5%";
        on-scroll-down = "${pkgs.brightnessctl}/bin/brightnessctl set 5%-";
      };

      "battery" = {
        format = "{icon} {percent}% {ac}";
        icon-ac = "";
        icon-charging = "󰂄";
        icon-full = "󰁹";
        icons = [
          "󰂎"
          "󰁺"
          "󰁻"
          "󰁼"
          "󰁽"
          "󰁾"
          "󰁿"
          "󰂀"
          "󰂁"
          "󰂂"
          "󰁹"
        ];
      };

      "tray" = {
        icon-size = 16;
        spacing = 5;
      };
    };
  };

  systemd.user.services.cliphist = {
    Unit = {
      Description = "Clipboard history";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --type text --watch ${pkgs.cliphist}/bin/cliphist store";
      Restart = "on-failure";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
