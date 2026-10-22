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
    matugen # color
    volantes-cursors # cursors
    pkgs.fetch # 3D fastfetch

    # --- KDE ---
    kdePackages.kdeconnect-kde # for phone
    pkgs.kdePackages.dolphin # file manager
    pkgs.kdePackages.plasma-integration
    pkgs.kdePackages.kio-extras
    pkgs.kdePackages.kio-fuse

    adwsteamgtk # steam theme
    lm_sensors # temp
    pciutils # various useful tools
    nvtopPackages.nvidia # for gpu
    config.boot.kernelPackages.cpupower # for cpu
    localsend # send files to nearby devices
    appimage-run # for appimage
    python3 # python3
    gcc # GNU compiler

  ];
}
