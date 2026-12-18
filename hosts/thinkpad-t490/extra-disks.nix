{ ... }:

{
  # Carte SD 125 Go (exFAT) du ThinkPad.
  # Le lecteur est déjà couvert par rtsx_pci_sdmmc dans
  # hardware-configuration.nix.
  boot.supportedFilesystems = [ "exfat" ];

  fileSystems."/home/lain/SDCard" = {
    device = "/dev/disk/by-uuid/7B2B-7418";
    fsType = "exfat";
    options = [
      "defaults"
      "noatime"
      "nofail"
      "uid=1000"
      "gid=100"
      "umask=0022"
    ];
  };
}
