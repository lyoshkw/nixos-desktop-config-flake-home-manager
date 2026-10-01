{ config, pkgs, ... }:

{
  home.username = "lain";
  home.homeDirectory = "/home/lain";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  # ============================================================
  # Applications utilisateur
  # ============================================================

  home.packages = with pkgs; [
    fastfetch
    foot
    fuzzel
    libnotify
    slurp
    wl-clipboard
  ];

  # ============================================================
  # Baloo (désactiver l'indexation de fichiers)
  # ============================================================

  xdg.configFile."baloofilerc".text = ''
    [Basic Settings]
    Indexing-Enabled=false
  '';

  # ============================================================
  # LibreWolf
  # ============================================================

  programs.librewolf = {
    enable = true;

    languagePacks = [ "fr" ];

    profiles.default = {
      isDefault = true;
      settings = {
        # Définit le français comme langue prioritaire
        "intl.locale.requested" = "fr,en-US";
        "intl.accept_languages" = "fr-fr, fr, en-us, en";
        "spellchecker.dictionary" = "fr-moderne";
      };
    };
  };

  # ============================================================
  # Mako
  # ============================================================
  services.mako = {
    enable = true;

    settings = {
      font = "Libertinus Mono 11";
      padding = "14,20";
      width = 350;
      height = 120;
      default-timeout = 5000;
      layer = "overlay";
      anchor = "top-right";
      border-size = 2;
      border-radius = 4;
      include = "~/.config/mako/themes/matugen";
    };
  };

  # ============================================================
  # Git
  # ============================================================
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "lyoshkw";
        email = "209249477+lyoshkw@users.noreply.github.com";
      };

      credential.helper = "store";
    };
  };

  # ============================================================
  # Foot
  # ============================================================
  xdg.configFile."foot/foot.ini".text = ''
   [main]
   font=Libertinus Mono:size=10
   pad=7x7
   include=~/.config/foot/themes/matugen.ini

   [cursor]
   blink=no
   blink-rate=500

   [bell]
   urgent=no
   
   [csd]
   preferred=none
   border-width=0
   
   [key-bindings]
   clipboard-copy=Control+Shift+c
   clipboard-paste=Control+Shift+v

   scrollback-up-line=Control+Shift+Up
   scrollback-down-line=Control+Shift+Down
   scrollback-up-page=Control+Shift+Page_Up
   scrollback-down-page=Control+Shift+Page_Down
  '';

  # ============================================================
  # Fish
  # ============================================================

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

   # ============================================================
   # Starship
   # ============================================================
   programs.starship = {
    enable = true;
    enableFishIntegration = true;
   };

   # ============================================================
   # Fastfetch
   # ============================================================
   xdg.configFile."fastfetch/config.jsonc".source =
     ./fastfetch/config.jsonc;

   # ============================================================
   # Fuzzel
   # ============================================================
   xdg.configFile."fuzzel/fuzzel.ini".text = ''
    include=~/.config/fuzzel/themes/matugen

    [main]
    font=Libertinus Mono:size=11
    prompt=❯ 
    icons-enabled=false
    terminal=foot
    layer=overlay
    width=45
    horizontal-pad=20
    vertical-pad=14
    inner-pad=10

    [border]
    width=2
    radius=4
  '';
   #============================================================
   # Mako & Grim
   #============================================================
     # Screenshot
   home.file.".local/bin/screenshot-area" = {
     text = ''
       spectacle --region --background
     '';
     executable = true;
   };
  # ============================================================
  # Matugen / Katugen
  # ============================================================

  # Configuration + templates Matugen
  xdg.configFile."matugen" = {
  source = ./matugen;
  force = true;
  };

  # Helper Katugen utilisé par les post_hooks de Matugen
  home.file.".local/share/katugen/template-apply.sh" = {
  source = ./scripts/template-apply.sh;
  executable = true;
  force = true;
  };

  # Génération du thème depuis le wallpaper
  home.file.".local/bin/matugen-generate.sh" = {
  source = ./scripts/matugen-generate.sh;
  executable = true;
  force = true;
  };

  # Mise à jour de la palette Starship
  home.file.".local/bin/starship-matugen" = {
  source = ./scripts/starship-matugen;
  executable = true;
  force = true;
  };

  # Surveillance du wallpaper KDE
  home.file.".local/bin/kde-wallpaper-matugen" = {
  source = ./scripts/kde-wallpaper-matugen;
  executable = true;
  force = true;
  };

  systemd.user.services.kde-wallpaper-matugen = {
  Unit = {
    Description = "Matugen wallpaper watcher";
    After = [ "graphical-session.target" ];
    PartOf = [ "graphical-session.target" ];
  };

  Service = {
    ExecStart = "%h/.local/bin/kde-wallpaper-matugen";
    Restart = "always";
    RestartSec = 2;
  };

  Install = {
    WantedBy = [ "graphical-session.target" ];
  };
 };
}
