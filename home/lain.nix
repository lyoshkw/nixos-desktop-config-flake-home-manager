{
  pkgs,
  inputs,
  lib,
  hostAttr, # "desktop" ou "thinkpad-t490", fourni par extraSpecialArgs
  ...
}:

{
  imports = [
    inputs.mangowm.hmModules.mango

    inputs.luciole.homeModules.default

    # PROGRAMS

    ./programs/icons.nix
    ./programs/librewolf.nix
    ./programs/mako.nix
    ./programs/git.nix
    ./programs/foot.nix
    ./programs/fish.nix
    ./programs/starship.nix
    ./programs/fastfetch.nix
    ./programs/rofi.nix
    ./programs/btop.nix
    ./programs/luciole.nix
    ./programs/zathura.nix
    ./programs/cava.nix
    ./programs/vesktop.nix
    ./programs/zed.nix
    ./programs/cli-tools.nix
    ./programs/mangobar.nix
    ./programs/wlogout.nix
    ./programs/neovim.nix

    # SESSION (commun)

    ./common/mango.nix
    ./common/session-services.nix

    # THEME

    ./matugen.nix
  ]
  # Spécifique desktop : OBS (streaming) et binds Fsociety.
  ++ lib.optionals (hostAttr == "desktop") [ ./programs/obs.nix ./desktop ]
  # Spécifique ThinkPad : batterie, luminosité, profil d'alimentation…
  ++ lib.optionals (hostAttr == "thinkpad-t490") [ ./thinkpad ];

  home = {
    username = "lain";
    homeDirectory = "/home/lain";

    stateVersion = "26.05";
    enableNixpkgsReleaseCheck = false;

    sessionVariables.EDITOR = "zeditor";

    packages = with pkgs; [
      libnotify
      firefoxpwa
      patchelf

      # APPLICATIONS
    ];

    file = {
      ".local/share/applications/blueman-matugen.desktop".text = ''
        [Desktop Entry]
        Name=Bluetooth Manager Matugen
        Exec=/home/lain/.local/bin/blueman-manager-matugen
        Icon=blueman
        Type=Application
        Terminal=false
        Categories=System;
      '';

      ".local/share/applications/network-editor-matugen.desktop".text = ''
        [Desktop Entry]
        Name=Network Connections Matugen
        Exec=/home/lain/.local/bin/nm-connection-editor-matugen
        Icon=preferences-system-network
        Type=Application
        Terminal=false
        Categories=System;
      '';

      ".local/share/applications/pavucontrol-matugen.desktop".text = ''
        [Desktop Entry]
        Name=Volume Control Matugen
        Exec=/home/lain/.local/bin/pavucontrol-matugen
        Icon=audio-volume-high
        Type=Application
        Terminal=false
        Categories=AudioVideo;
      '';

      ".local/bin/blueman-manager-matugen" = {
        source = ./scripts/blueman-manager-matugen;
        executable = true;
        force = true;
      };

      ".local/bin/nm-connection-editor-matugen" = {
        source = ./scripts/nm-connection-editor-matugen;
        executable = true;
        force = true;
      };

      ".local/bin/pavucontrol-matugen" = {
        source = ./scripts/pavucontrol-matugen;
        executable = true;
        force = true;
      };

    };
  };

  programs.home-manager.enable = true;

  # SPOTIFY / SPICETIFY

  programs.spicetify =
    let
      spicePkgs = inputs.spicetify.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;

      enabledExtensions = with spicePkgs.extensions; [
        adblockify
        hidePodcasts
        shuffle
      ];

      theme = spicePkgs.themes.default;
    };
}
