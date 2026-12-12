{ ... }:

{
  # --- Nix store & build ---
  nix.settings = {
    auto-optimise-store = true;
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  services = {
    # --- SSD ---
    fstrim.enable = true;

    # --- Logs ---
    journald.settings.Journal = {
      SystemMaxUse = "200M";
      SystemMaxFileSize = "50M";
    };

    # --- Firmware ---
    fwupd.enable = true;
  };

  # --- Swap compressé ---
  zramSwap = {
    enable = true;
    memoryPercent = 50;
    algorithm = "zstd";
  };

  # --- Stabilité mémoire ---
  boot.kernel.sysctl = {
    # zram est prioritaire sur le swap disque : on veut que le noyau
    # l'utilise volontiers (recommandation usuelle pour zram = 100).
    "vm.swappiness" = 100;
    "vm.vfs_cache_pressure" = 50;
  };

  systemd.oomd = {
    enable = true;
    enableRootSlice = true;
  };

  # --- Documentation ---
  documentation.nixos.enable = false;

  # --- Réseau ---
  networking.nftables.enable = true;
}
