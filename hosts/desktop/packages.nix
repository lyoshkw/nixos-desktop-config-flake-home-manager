{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    thunderbird # email
    unzip # zip
    unrar-free # for .rar
    sshfs # ssh
    rkvm # virtual kvm 
    proton-vpn # vpn
    bitwarden-desktop # password manager
    nomacs # images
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
    nvtopPackages.nvidia # for gpu
    config.boot.kernelPackages.cpupower # for cpu
    localsend # send files to nearby devices
    appimage-run # for appimage
    python3 # python3
    gcc # GNU compiler
    
    # --- Wine ---
    wineWow64Packages.stable
    winetricks

  ];
}
