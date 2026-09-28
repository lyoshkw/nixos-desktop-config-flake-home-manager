{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    bat # better cat
    fastfetch # show info in terminal
    kitty # terminal 
    neovim # Vim-based text editor
    vscode # text editor
    thunderbird # email
    unzip # zip
    unrar-free # for .rar
    htop # info about task and processus
    fff # fucking fast termninal file manager 
    cava # music animation
    sshfs # ssh
    rkvm # virtual kvm 
    vesktop # client discord
    proton-vpn # vpn
    bitwarden-desktop # password manager
    bleachbit # clean unused files etc
    nomacs # images
    qutebrowser # keyboard browser
    mpv # media player

    # --- KDE ---
    kdePackages.kdeconnect-kde # for phone
    kde-rounded-corners # plugins for rounded corner 
    kdePackages.partitionmanager # drive partition manager
    polonium # tilling window 
    plasma-panel-colorizer # bar customizer
    plasmusic-toolbar # music widget
    matugen # color
    pkgs.kdePackages.qtstyleplugin-kvantum #theme
    volantes-cursors # cursors

    adwsteamgtk # steam theme
    lm_sensors # temp
    pciutils # various useful tools
    coreutils # GNU Core Utilities
    nvtopPackages.nvidia # for gpu
    config.boot.kernelPackages.cpupower # for cpu
    onlyoffice-desktopeditors # free microslop 365
    ripgrep # better grep
    localsend # send files to nearby devices
    appimage-run # for appimage
    tldr # better man 
    firefoxpwa # extension for librewolf
    python3 # python3
    gcc # GNU compiler
    
    # --- Wine ---
    wineWow64Packages.stable
    winetricks

 (btop.override {
      cudaSupport = true;
    })

  ];
}
