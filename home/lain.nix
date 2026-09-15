{ config, pkgs, ... }:

{
  home.username = "lain";
  home.homeDirectory = "/home/lain";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "lyoshkw";
        email = "209249477+lyoshkw@users.noreply.github.com";
      };

      credential.helper = "store";
    };
  };

  home.file.".config/kitty/kitty.conf".source = ./kitty/kitty.conf;
  home.file.".config/kitty/hyprlain.conf".source = ./kitty/hyprlain.conf;

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      fastfetch

      set_color d4758c
      shuf -n 1 ~/.config/lain_quotes
      set_color normal

      set -U fish_greeting ""
    '';

    shellInit = ''
      fish_add_path /usr/local/bin
      fish_add_path ~/.local/bin
    '';

    functions = {
      nixclean = {
        description = "Nettoyage des anciennes générations Nix";
        body = ''
          sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations +2
          sudo nix-collect-garbage
        '';
      };

      nixupdate = {
        description = "Mise à jour de NixOS";
        body = ''
          sudo nix flake update --flake /etc/nixos
          sudo nixos-rebuild switch --flake /etc/nixos#desktop
        '';
      };

      nrs = {
        description = "Rebuild NixOS";
        body = ''
          sudo nixos-rebuild switch --flake /etc/nixos#desktop
        '';
      };
    };
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fuzzel = {
    enable = true;

    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=11";
        prompt = "❯ ";
        icon-theme = "Papirus-Dark";
        terminal = "kitty";
        layer = "overlay";
        width = 45;
        horizontal-pad = 20;
        vertical-pad = 14;
        inner-pad = 10;
      };

      colors = {
        background = "000000ee";
        text = "c1b48eff";
        match = "ce7688ff";
        selection = "1a1a1aff";
        selection-text = "c1b48eff";
        selection-match = "ce7688ff";
        border = "804654ff";
      };

      border = {
        width = 2;
        radius = 4;
      };
    };
  };
}