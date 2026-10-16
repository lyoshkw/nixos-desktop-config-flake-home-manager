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
    cliphist
    wl-clipboard
    bluez
    networkmanagerapplet
    blueman
    pavucontrol
    playerctl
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
      
      "modules-center" = [];

      "modules-right" = [
            "custom/player"
            "custom/clipboard"
            "custom/bluetooth"
            "network"
            "custom/kdeconnect"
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
  "on-click" = "nm-connection-editor";
};

pulseaudio = {
  format = "{icon} {volume}%";
  "format-muted" = "󰝟";
  "on-click" = "pavucontrol";
  "on-scroll-up" = "wpctl set-volume @DEFAULT_SINK@ 2%+";
  "on-scroll-down" = "wpctl set-volume @DEFAULT_SINK@ 2%-";
};

"custom/bluetooth" = {
  exec = "bash -lc 'bluetoothctl show | grep -q \"Powered: yes\" && printf \"󰂯\" || printf \"󰂲\"'";
  interval = 5;
  format = "{}";
  "on-click" = "blueman-manager";
};


      # Luminosité
      backlight = {
        format = "{icon} {percent}%";
        "on-scroll-up" = "brightnessctl set +5%";
        "on-scroll-down" = "brightnessctl set 5%-";
      };

      # Lecteur multimédia
      "custom/player" = {
        exec = "playerctl metadata --format '{{artist}} - {{title}}' 2>/dev/null || printf 'Aucun média'";
        interval = 2;
        format = "󰐊 {}";
        "on-click" = "playerctl play-pause";
        "on-click-right" = "playerctl next";
        "on-click-middle" = "playerctl previous";
      };

      # KDE Connect
      "custom/kdeconnect" = {
        exec = "printf '󰄡'";
        interval = 60;
        format = "{}";
        "on-click" = "kdeconnect-app";
      };

      "custom/clipboard" = {
        exec = "printf '󰅍'";
        interval = 60;
        format = "{}";
        "on-click" = "bash -lc 'cliphist list | fuzzel --dmenu | cliphist decode | wl-copy'";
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
