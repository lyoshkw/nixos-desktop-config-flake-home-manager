{ pkgs, ... }:

{
  # Éléments propres à Copland-OS (ThinkPad T490, portable).

  wayland.windowManager.mango.settings.bind = [
    # Profil d'alimentation (power-profiles-daemon)
    "SUPER,p,spawn,/home/lain/.local/bin/tlp-cycle"

    # Luminosité
    "NONE,XF86MonBrightnessUp,spawn,${pkgs.brightnessctl}/bin/brightnessctl set +5%"
    "NONE,XF86MonBrightnessDown,spawn,${pkgs.brightnessctl}/bin/brightnessctl set 5%-"
  ];

  # Cycle entre les profils d'alimentation (nom historique « tlp »).
  home.file.".local/bin/tlp-cycle" = {
    source = ./scripts/tlp-cycle;
    executable = true;
    force = true;
  };

  # Notifications Mako à chaque changement de profil d'alimentation,
  # manuel ou automatique (power-profiles-daemon est battery-aware).
  systemd.user.services.power-profile-notify =
    let
      power-profile-notify = pkgs.writeShellScriptBin "power-profile-notify" ''
        set -euo pipefail

        notify() {
          case "$1" in
            performance) label="Performance";        urgency="normal" ;;
            balanced)    label="Équilibré";          urgency="low" ;;
            power-saver) label="Économie d'énergie"; urgency="low" ;;
            *)           label="$1";                urgency="low" ;;
          esac

          ${pkgs.libnotify}/bin/notify-send -a "Profil d'alimentation" -u "$urgency" \
            -h string:x-canonical-private-synchronous:power-profile \
            "Profil d'alimentation : $label" "$1" || true
        }

        last="$(${pkgs.power-profiles-daemon}/bin/powerprofilesctl get)"

        ${pkgs.glib}/bin/gdbus monitor --system --dest net.hadess.PowerProfiles |
          while IFS= read -r line; do
            profile="$(printf '%s\n' "$line" |
              ${pkgs.gnused}/bin/sed -n "s/.*'ActiveProfile': <'\([^']*\)'>.*/\1/p")"
            [ -n "$profile" ] || continue
            [ "$profile" = "$last" ] && continue
            notify "$profile"
            last="$profile"
          done
      '';
    in
    {
      Unit = {
        Description = "Power profile change notifications (Mako)";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };

      Service = {
        Type = "simple";
        ExecStart = "${power-profile-notify}/bin/power-profile-notify";
        Restart = "always";
        RestartSec = 2;
      };

      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

  # Barre de statut : blocs propres au portable.
  # (« modules-right » est fusionné avec celui de programs/mangobar.nix.)
  services.mangobar.settings = {
    "modules-right" = [
      "backlight"
      "battery"
    ];

    # Luminosité de l'écran (ThinkPad T490 : intel_backlight)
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
      "on-scroll-up" = "${pkgs.brightnessctl}/bin/brightnessctl set +5%";
      "on-scroll-down" = "${pkgs.brightnessctl}/bin/brightnessctl set 5%-";
      "on-click" = "${pkgs.brightnessctl}/bin/brightnessctl set 50%";
    };

    # Batterie
    "battery" = {
      format = "{icon} {percent}% {ac}";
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
      "icon-charging" = "󰂄";
      "icon-full" = "󰁹";
      "icon-ac" = "";
    };
  };
}
