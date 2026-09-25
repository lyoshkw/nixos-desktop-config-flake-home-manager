{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    librewolf # web browser
    fastfetch # show info in terminal
    kitty # terminal 
    neovim # Vim-based text editor
    vscode # text editor
    fish # shell 
    starship # prompt
    git # github
    thunderbird # email
    unzip # zip
    unrar-free # for .rar
    htop # info about task and processus
    yazi # file explorer in terminal
    cava # music animation
    sshfs # ssh
    rkvm # virtual kvm 
    vesktop # client discord
    proton-vpn # vpn
    bitwarden-desktop # password manager
    bleachbit # clean unused files etc


    # --- KDE ---
    kde-rounded-corners # plugins for rounded corner 
    kdePackages.partitionmanager # drive partition manager
    polonium # tilling window 
    plasma-panel-colorizer # bar customizer
    plasmusic-toolbar # music widget
    kara # virtual desk widget 
    matugen # color
    pkgs.kdePackages.qtstyleplugin-kvantum #theme

    adwsteamgtk # steam theme
    lm_sensors # temp
    pciutils # various useful tools
    coreutils # GNU Core Utilities
    nvtopPackages.nvidia # for gpu
    config.boot.kernelPackages.cpupower # for cpu
    onlyoffice-desktopeditors # free microslop 365
    ripgrep # better grep
    kdePackages.kdeconnect-kde # for phone
    haruna # play video 
    localsend # send files to nearby devices
    appimage-run # for appimage
    tldr # better man 
    firefoxpwa # extension for librewolf
    python3 # python3
    gcc
    # --- Wine ---
    wineWow64Packages.stable
    winetricks

 (btop.override {
      cudaSupport = true;
    })

  ];
}
