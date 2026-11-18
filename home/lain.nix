{ pkgs, inputs, ... }:

{
  home.username = "lain";
  home.homeDirectory = "/home/lain";

  home.stateVersion = "26.05";

  programs.home-manager.enable = true;

  imports = [

    inputs.mangowm.hmModules.mango

    # PROGRAMS

    ./programs/dolphin.nix
    ./programs/librewolf.nix
    ./programs/mako.nix
    ./programs/git.nix
    ./programs/foot.nix
    ./programs/fish.nix
    ./programs/starship.nix
    ./programs/fastfetch.nix
    ./programs/rofi.nix
    ./programs/btop.nix
    ./programs/zathura.nix
    ./programs/cava.nix
    ./programs/vesktop.nix
    ./programs/zed.nix
    ./programs/cli-tools.nix
    ./programs/mangobar.nix
    ./programs/wlogout.nix
    ./programs/neovim.nix

    # DESKTOP

    ./desktop/mango.nix
    ./desktop/session-services.nix

    # THEME

    ./matugen.nix

  ];

  # SPOTIFY / SPICETIFY

  programs.spicetify = let
  spicePkgs = inputs.spicetify.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    enable = true;

    enabledExtensions = with spicePkgs.extensions; [
      adblockify
      hidePodcasts
      shuffle
    ];

    theme = spicePkgs.themes.default;
  };

  home.packages = with pkgs; [
    libnotify
    firefoxpwa
    patchelf
    # APPLICATIONS
     inputs.drift.packages."x86_64-linux".default
  ];

  home.file.".local/bin/screenshot-area" = {
    text = ''
      #!/usr/bin/env bash
      set -euo pipefail

      dir="$HOME/Images/Screenshots"
      mkdir -p "$dir"

      geometry="$(slurp)" || exit 0
      [[ -n "$geometry" ]] || exit 0

      grim -g "$geometry" \
        "$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
    '';
    executable = true;
  };
}
