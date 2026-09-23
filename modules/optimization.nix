{ config, pkgs, ... }:
{


  # --- Nix store & build ---
  nix.settings.auto-optimise-store = true;
  nixpkgs.config.allowUnfree = true;

  # --- SSD ---
services.fstrim.enable = true;

  # --- Swap compressé ---
zramSwap = {
  enable = true;
  memoryPercent = 50;
  algorithm = "zstd";
};

 # --- Stabilité mémoire ---
boot.kernel.sysctl = {
  "vm.swappiness" = 10;
  "vm.vfs_cache_pressure" = 50;
<<<<<<< Updated upstream
  "vm.max_map_count" = 16777216;
=======
>>>>>>> Stashed changes
};

systemd.oomd.enable = true;
systemd.oomd.enableRootSlice = true;
  # --- Logs ---
  services.journald.settings.Journal = {
    SystemMaxUse = "200M";
    SystemMaxFileSize = "50M";
  };

  # --- Documentation ---
  documentation.nixos.enable = false;
  documentation.man.enable = true;

  # --- Réseau ---
  networking.nftables.enable = true;

  # --- Firmware ---
  services.fwupd.enable = true;
   
  # --- Modern command ---
  nix.settings.experimental-features = [
 "nix-command"
 "flakes"

 ];

nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 14d";
};
 
}