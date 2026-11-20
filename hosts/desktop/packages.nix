{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    spotify # music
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
    adwsteamgtk # steam theme
    nvtopPackages.nvidia # for gpu
    config.boot.kernelPackages.cpupower # for cpu
    localsend # send files to nearby devices
    appimage-run # for appimage
    python3 # python3
    gcc # GNU compiler
    nextcloud-client # server cloud drive
    tailscale # server things
    # --- KDE ---
    kdePackages.kdeconnect-kde # for phone
  ];
}
