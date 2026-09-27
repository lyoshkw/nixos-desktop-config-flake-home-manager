{ config, pkgs, ... }:

{
  home.username = "lain";
  home.homeDirectory = "/home/lain";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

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
  # Kitty
  # ============================================================

  home.file.".config/kitty/kitty.conf".source = ./kitty/kitty.conf;
  home.file.".config/kitty/hyprlain.conf".source = ./kitty/hyprlain.conf;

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

  home.packages = [
    pkgs.fuzzel
  ];

  xdg.configFile."fuzzel/fuzzel.ini".text = ''
    include=~/.config/fuzzel/themes/matugen

    [main]
    font=Libertinus Mono:size=11
    prompt=❯ 
    icons-enabled=false
    terminal=kitty
    layer=overlay
    width=45
    horizontal-pad=20
    vertical-pad=14
    inner-pad=10

    [border]
    width=2
    radius=4
  '';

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
