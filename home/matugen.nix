{ ... }:

{
  xdg.configFile."matugen" = {
    source = ./matugen;
    force = true;
  };

  home.file.".local/share/katugen/template-apply.sh" = {
    source = ./scripts/template-apply.sh;
    executable = true;
    force = true;
  };

  home.file.".local/bin/matugen-generate.sh" = {
    source = ./scripts/matugen-generate.sh;
    executable = true;
    force = true;
  };

  home.file.".local/bin/starship-matugen" = {
    source = ./scripts/starship-matugen;
    executable = true;
    force = true;
  };

  home.file.".local/bin/kde-wallpaper-matugen" = {
    source = ./scripts/kde-wallpaper-matugen;
    executable = true;
    force = true;
  };

  home.activation.prepareMangobarStyle = ''
    mkdir -p "$HOME/.config/mangobar"
    if [ -L "$HOME/.config/mangobar/style.css" ]; then
      rm "$HOME/.config/mangobar/style.css"
    fi
  '';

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