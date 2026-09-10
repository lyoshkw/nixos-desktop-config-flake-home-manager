{
  description = "NixOS configuration - Lain";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
    in
    {
      # ========================================
      # DESKTOP
      # ========================================

      nixosConfigurations.desktop =
        nixpkgs.lib.nixosSystem {
          inherit system;

          modules = [
            # Configuration commune
            ./configuration.nix

            # Configuration matérielle Desktop
            ./hosts/desktop/hardware-configuration.nix

            # Modules spécifiques Desktop
            ./hosts/desktop/boot.nix
            ./hosts/desktop/desktop.nix
            ./hosts/desktop/hardware.nix
            ./hosts/desktop/networking.nix
            ./hosts/desktop/packages.nix
            ./hosts/desktop/power.nix
            ./hosts/desktop/nvidia.nix
            ./hosts/desktop/services.nix
            ./hosts/desktop/extra-disks.nix
            ./hosts/desktop/remote-access.nix
            ./hosts/desktop/users.nix

            # Modules communs
            ./modules/appimage.nix
            ./modules/audio.nix
            ./modules/bluetooth.nix
            ./modules/fonts.nix
            ./modules/gaming.nix
            ./modules/locale.nix
            ./modules/optimization.nix
            ./modules/sddm.nix

            # ========================================
            # HOME MANAGER
            # ========================================

            home-manager.nixosModules.home-manager

            {
              home-manager.users.lain = import ./home/lain.nix;
            }
          ];
        };
    };
}