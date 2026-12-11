{ ... }:
{
  programs.luciole = {
    enable = true;

    settings.browser = {
      color_scheme = "auto";
      view_mode = "grid";

      # Optimisations des performances
      show_drives = false;
      show_network = false;
      show_recent = false;
      calculate_folder_sizes = false;
    };
  };

  # Les associations MIME sont gérées à la main dans ~/.config/mimeapps.list
  # (`xdg.mimeApps.enable` est désactivé, donc déclarer defaultApplications
  # ici n'aurait aucun effet). Le paquet fournit déjà
  # `dev.noctalia.luciole.desktop`, inutile de dupliquer un fichier .desktop.
}
