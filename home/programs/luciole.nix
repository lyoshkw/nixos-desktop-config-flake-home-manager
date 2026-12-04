{ inputs, ... }:
{
  programs.luciole = {
    enable = true;
    settings.browser = {
      color_scheme = "auto";
      view_mode = "grid";
    };
  };

  xdg.mimeApps.defaultApplications = {
    "inode/directory" = "luciole-file-manager.desktop";
  };

  home.file.".local/share/applications/luciole-file-manager.desktop".text = ''
    [Desktop Entry]
    Name=Luciole
    Comment=File Manager
    Exec=luciole %U
    Icon=luciole
    Type=Application
    Terminal=false
    Categories=System;FileTools;
    MimeType=inode/directory;
  '';
}
