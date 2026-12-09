{
  description = "NixOS configuration - Lain";

  inputs = {
    luciole.url = "github:noctalia-dev/luciole";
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

    spicetify = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      mangowm,
      ...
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
                xdg-desktop-portal-wlr = prev.xdg-desktop-portal-wlr.overrideAttrs (_old: {
                  version = "0.9.0";

                  src = final.fetchFromGitHub {
                    owner = "emersion";
                    repo = "xdg-desktop-portal-wlr";
                    tag = "v0.9.0";
                    hash = "sha256-ZfqItKmh/z1LK8XdfdQxxV4FsKdyGGFZb33iuCLogPE=";
                  };
                });

                firefoxpwa-unwrapped = prev.firefoxpwa-unwrapped.overrideAttrs (_old: {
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

          ({ ... }: { services.gvfs.enable = true; })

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
          ./modules/sops.nix
          ./modules/tailscale.nix

          inputs.sops-nix.nixosModules.sops

          # ========================================
          # HOME MANAGER
          # ========================================

          home-manager.nixosModules.home-manager

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;

              sharedModules = [
                inputs.spicetify.homeManagerModules.spicetify
              ];

              extraSpecialArgs = {
                inherit inputs;
              };

              users.lain = import ./home/lain.nix;
            };
          }
        ];
      };
    };
}
