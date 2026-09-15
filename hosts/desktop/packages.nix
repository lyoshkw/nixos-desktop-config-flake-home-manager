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
    kara # virtual desktop widget for kde plasma
    kde-rounded-corners # plugins for rounded corner 
    rkvm # virtual kvm 
    vesktop # client discord
    proton-vpn # vpn
    bitwarden-desktop # password manager
    bleachbit # clean unused files etc
    kdePackages.partitionmanager # drive partition manager
    protonplus # proton for steam
    adwsteamgtk # steam theme
    lm_sensors # temp
    pciutils # various useful tools
    nvtopPackages.nvidia # for gpu
    config.boot.kernelPackages.cpupower # for cpu
    onlyoffice-desktopeditors # free microslop 365
    ripgrep # better grep
    kdePackages.kdeconnect-kde # for phone
    haruna # play video 
    localsend # send files to nearby devices
    fuzzel # app launcher
    appimage-run # for appimage
    # --- Wine ---
    wineWow64Packages.stable
    winetricks

 (btop.override {
      cudaSupport = true;
    })

  ];
}
