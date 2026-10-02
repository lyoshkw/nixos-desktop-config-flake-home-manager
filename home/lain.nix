{pkgs, ... }:

{
  home.username = "lain";
  home.homeDirectory = "/home/lain";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;
  
  imports = [

    # PROGRAMS

    ./programs/librewolf.nix
    ./programs/mako.nix
    ./programs/git.nix
    ./programs/foot.nix
    ./programs/fish.nix
    ./programs/starship.nix
    ./programs/fastfetch.nix
    ./programs/fuzzel.nix
    ./programs/qutebrowser.nix
    ./programs/btop.nix
    ./programs/zathura.nix
    ./programs/cava.nix
    ./programs/vesktop.nix
    ./programs/vscode.nix
    ./programs/cli-tools.nix

    # DESKTOP

    ./desktop/kde.nix

    # THEME

    ./matugen.nix

  ];
  
  home.packages = with pkgs; [
  libnotify
  firefoxpwa
];

  home.file.".local/bin/screenshot-area" = {
    text = ''
      spectacle --region --background
    '';
    executable = true;
   };
}
