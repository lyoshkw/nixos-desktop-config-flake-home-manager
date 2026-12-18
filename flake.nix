{
  description = "NixOS configuration - Lain";

  inputs = {
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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

      # Compatibilité FirefoxPWA 2.20.1 / Firefox 158.
      # Défini une seule fois et partagé par les deux hôtes.
      commonOverlay = final: prev: {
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
      };

      # Socle minimal partagé : de quoi démarrer, se connecter au réseau,
      # avoir un utilisateur et déchiffrer les secrets sops.
      baseModules = [
        ./configuration.nix

        ./modules/boot.nix
        ./modules/display.nix
        ./modules/hardware.nix
        ./modules/locale.nix
        ./modules/networking.nix
        ./modules/optimization.nix
        ./modules/sops.nix
        ./modules/users.nix
      ];

      # Pile complète : session MangoWC, Home Manager, apps, jeu…
      # Utilisée par les deux hôtes.
      desktopModules = [
        ./modules/appimage.nix
        ./modules/audio.nix
        ./modules/bluetooth.nix
        ./modules/desktop.nix
        ./modules/fonts.nix
        ./modules/gamemode.nix
        ./modules/gaming.nix
        ./modules/packages.nix
        ./modules/services.nix
        ./modules/tailscale.nix
      ];

      # Base commune aux profils Home Manager.
      homeManagerBase = {
        useGlobalPkgs = true;
        useUserPackages = true;

        # Si un fichier existant entre en conflit avec un fichier géré par
        # Home Manager, le déplace en « <fichier>.hm-bak » au lieu de faire
        # échouer toute l'activation (cas de ~/.config/zed/settings.json).
        backupFileExtension = "hm-bak";
      };

      # Même profil utilisateur, seul l'hôte passé à fish (`nrs`) change.
      mkHomeManager =
        hostAttr:
        homeManagerBase
        // {
          sharedModules = [ inputs.spicetify.homeManagerModules.spicetify ];
          extraSpecialArgs = {
            inherit inputs;
            inherit hostAttr;
          };
          users.lain = import ./home/lain.nix;
        };

      homeManager = mkHomeManager "desktop";
      homeManagerThinkPad = mkHomeManager "thinkpad-t490";

      # `hostModules` contient uniquement le spécifique machine.
      # `extraModules` permet d'ajouter la pile desktop à un seul hôte.
      mkHost =
        {
          hostDir,
          hostModules,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          system = hostPlatform;

          modules =
            baseModules
            ++ map (module: hostDir + "/${module}") hostModules
            ++ extraModules
            ++ [ inputs.sops-nix.nixosModules.sops ];
        };
    in

    {
      # ========================================
      # DESKTOP (Fsociety)
      # ========================================
      nixosConfigurations.desktop = mkHost {
        hostDir = ./hosts/desktop;
        hostModules = [
          "hardware-configuration.nix"
          "networking.nix"
          "power.nix"
          "nvidia.nix"
          "services.nix"
          "extra-disks.nix"
          "remote-access.nix"
        ];
        extraModules = [
          { nixpkgs.overlays = [ commonOverlay ]; }
          mangowm.nixosModules.mango
        ]
        ++ desktopModules
        ++ [
          home-manager.nixosModules.home-manager
          { home-manager = homeManager; }
        ];
      };

      # ========================================
      # THINKPAD T490 (Copland-OS)
      # Pile complète comme le desktop (MangoWC, Home Manager, apps, jeu),
      # avec matériel spécifique (GPU Intel, écran interne) et autologin.
      # Garde rkvm client + /mnt/desktop.
      # ========================================
      nixosConfigurations.thinkpad-t490 = mkHost {
        hostDir = ./hosts/thinkpad-t490;
        hostModules = [
          "hardware-configuration.nix"
          "networking.nix"
          "power.nix"
          "graphics.nix"
          "graphical.nix"
          "gaming.nix"
          "services.nix"
          "extra-disks.nix"
          "remote-access.nix"
        ];
        extraModules = [
          { nixpkgs.overlays = [ commonOverlay ]; }
          mangowm.nixosModules.mango
        ]
        ++ desktopModules
        ++ [
          home-manager.nixosModules.home-manager
          { home-manager = homeManagerThinkPad; }
        ];
      };
    };
}
