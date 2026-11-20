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

        drift = {
      url = "github:socatlolmeow/drift";
      inputs.nixpkgs.follows = "nixpkgs";
    };

        spicetify = {
     url = "github:Gerg-L/spicetify-nix";
     inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      mangowm,
      mangobar,
      drift,
      spicetify,

    }@inputs:

    let
      hostPlatform = "x86_64-linux";
    in

    {
      # ========================================
      # DESKTOP
      # ========================================

       nixosConfigurations.desktop = nixpkgs.lib.nixosSystem {
       system = hostPlatform;

        modules = [

          # FirefoxPWA 2.20.1 : compatibilité Firefox 158
          ({ ... }: {
            nixpkgs.overlays = [
              (final: prev: {
                xdg-desktop-portal-wlr =
                  prev.xdg-desktop-portal-wlr.overrideAttrs (old: {
                    version = "0.9.0";
                    src = final.fetchFromGitHub {
                      owner = "emersion";
                      repo = "xdg-desktop-portal-wlr";
                      tag = "v0.9.0";
                      hash = "sha256-ZfqItKmh/z1LK8XdfdQxxV4FsKdyGGFZb33iuCLogPE=";
                    };
                  });

                firefoxpwa-unwrapped = prev.firefoxpwa-unwrapped.overrideAttrs (old: {
                  version = "2.20.1";

                  src = final.fetchFromGitHub {
                    owner = "filips123";
                    repo = "PWAsForFirefox";
                    tag = "v2.20.1";
                    hash = "sha256-kOtdGRW2DN0qQLrtvbsywBdGlM/1cboQGu2NM7cO8E8=";
                  };

                  cargoHash = "sha256-Uxi/ujhtRK8TbRZTj7cQB9P7hD5Qao7K2rqeNXWLhXQ=";

                  preConfigure = ''
                    sed -i 's;version = "0.0.0";version = "2.20.1";' Cargo.toml
                    sed -zi 's;name = "firefoxpwa"\nversion = "0.0.0";name = "firefoxpwa"\nversion = "2.20.1";' Cargo.lock
                    sed -i $'s;DISTRIBUTION_VERSION = \'0.0.0\';DISTRIBUTION_VERSION = \'2.20.1\';' userchrome/profile/chrome/pwa/chrome.sys.mjs
                  '';
                });
              })
            ];
          })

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
          ./modules/firefoxpwa.nix
          ./modules/locale.nix
          ./modules/optimization.nix

          # ========================================
          # HOME MANAGER
          # ========================================

          home-manager.nixosModules.home-manager

          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

              home-manager.sharedModules = [
              inputs.spicetify.homeManagerModules.spicetify
             ];


            home-manager.extraSpecialArgs = {
              inherit inputs;
            };

            home-manager.users.lain = import ./home/lain.nix;
          }
        ];
      };
    };
}
