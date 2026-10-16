{
  description = "NixOS configuration - Lain";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mangobar = {
      url = "github:mangowm/mangobar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    mangowm,
    mangobar,
  
  }@inputs:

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
            # ========================================
            # CONFIGURATION COMMUNE
            # ========================================
               
             mangowm.nixosModules.mango

            ./configuration.nix

            # ========================================
            # CONFIGURATION MATÉRIELLE DESKTOP
            # ========================================

            ./hosts/desktop/hardware-configuration.nix

            # ========================================
            # MODULES SPÉCIFIQUES DESKTOP
            # ========================================

            ./hosts/desktop/boot.nix
            ./hosts/desktop/desktop.nix
            ./hosts/desktop/gamemode.nix
            ./hosts/desktop/hardware.nix
            ./hosts/desktop/networking.nix
            ./hosts/desktop/packages.nix
            ./hosts/desktop/power.nix
            ./hosts/desktop/nvidia.nix
            ./hosts/desktop/gaming.nix
            ./hosts/desktop/services.nix
            ./hosts/desktop/extra-disks.nix
            ./hosts/desktop/remote-access.nix
            ./hosts/desktop/users.nix

            # ========================================
            # MODULES COMMUNS
            # ========================================

            ./modules/appimage.nix
            ./modules/audio.nix
            ./modules/bluetooth.nix
            ./modules/fonts.nix
            ./modules/librewolf.nix
            ./modules/locale.nix
            ./modules/optimization.nix
            ./modules/ly.nix
            ./modules/neovim.nix

            # ========================================
            # HOME MANAGER
            # ========================================

            home-manager.nixosModules.home-manager

            {
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;

  home-manager.extraSpecialArgs = {
    inherit inputs;
  };

  home-manager.users.lain = import ./home/lain.nix;
}
          ];
        };
    };
}
