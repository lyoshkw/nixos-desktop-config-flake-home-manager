{ pkgs, ... }:

{
  home.packages = with pkgs; [ rofi imagemagick ];

  # Configuration principale
  xdg.configFile."rofi/config.rasi".text = ''
    @theme "~/.config/rofi/themes/waybar-style.rasi"
  '';

  # Adaptation du thème HyprNova Waybar Style
  xdg.configFile."rofi/themes/waybar-style.rasi".text = ''
    configuration {
      modi: "drun,run";
      font: "Libertinus Mono 12";
      show-icons: true;
      drun-display-format: "{name}";
      hover-select: false;
    }

    @import "~/.config/rofi/colors.rasi"

    /* Fenêtre principale */
    window {
      location: center;
      anchor: center;
      width: 38%;
      height: 54%;
      border: 1px;
      border-color: @selected;
      border-radius: 30px;
      background-color: @background;
      transparency: "real";
    }

    /* Conteneur */
    mainbox {
      orientation: vertical;
      children: [ "inputbar", "message", "listview" ];
      background-color: transparent;
      spacing: 12px;
      margin: 0px;
      padding: 16px;
    }

    /* Bandeau avec fond d'écran */
    inputbar {
      children: [ "textbox-prompt-colon", "entry" ];
      orientation: horizontal;
      spacing: 12px;
      padding: 34px 24px;
      margin: 0px;
      border-radius: 20px;
      background-image: url("~/.cache/rofi-wallpaper-preview.png", both);
      background-color: @background;
      text-color: @text;
    }

    textbox-prompt-colon {
      expand: false;
      str: "⌕";
      padding: 12px;
      border-radius: 12px;
      background-color: @shade-bg;
      text-color: @text;
    }

    entry {
      expand: true;
      cursor: text;
      placeholder: "Rechercher une application...";
      placeholder-color: @foreground;
      padding: 12px 16px;
      border-radius: 12px;
      background-color: @shade-bg;
      text-color: @text;
    }

    /* Grille des applications */
    listview {
      columns: 2;
      lines: 6;
      cycle: true;
      dynamic: true;
      scrollbar: false;
      layout: vertical;
      reverse: false;
      fixed-height: true;
      fixed-columns: true;
      background-color: transparent;
      text-color: @text;
      spacing: 8px;
      margin: 0px;
      padding: 0px;
    }

    /* Applications */
        element {
      padding: 9px 12px;
      border-radius: 8px;
      background-color: #211c27;
      text-color: #eee8f5;
    }

    element normal.normal {
      background-color: #211c27;
      text-color: #eee8f5;
    }

    element alternate.normal {
      background-color: #292330;
      text-color: #eee8f5;
    }

    element normal.active {
      background-color: #292330;
      text-color: #eee8f5;
    }

    element alternate.active {
      background-color: #292330;
      text-color: #eee8f5;
    }

    element normal.urgent {
      background-color: #292330;
      text-color: #eee8f5;
    }

    element alternate.urgent {
      background-color: #292330;
      text-color: #eee8f5;
    }

    element selected {
      background-color: #b99adf;
      text-color: #211827;
    }

    element selected.normal {
      background-color: #b99adf;
      text-color: #211827;
    }

    element selected.active {
      background-color: #b99adf;
      text-color: #211827;
    }

    element selected.urgent {
      background-color: #b99adf;
      text-color: #211827;
    }

    element-text {
      background-color: transparent;
      text-color: inherit;
    }
    message {
      background-color: @shade-bg;
      border: 1px solid;
      border-color: @shade-border;
      border-radius: 12px;
      padding: 12px;
    }

    textbox {
      background-color: transparent;
      text-color: @text;
      vertical-align: 0.5;
    }
  '';


  # Thème indépendant pour les menus contextuels
  xdg.configFile."rofi/dmenu.rasi".text = ''
    @import "~/.config/rofi/colors.rasi"

    configuration {
      font: "Libertinus Mono 11";
      show-icons: false;
    }

    window {
      width: 32%;
      location: center;
      anchor: center;
      border: 1px;
      border-color: @selected;
      border-radius: 14px;
      background-color: @background;
      padding: 8px;
    }

    mainbox {
      children: [ inputbar, listview ];
      background-color: transparent;
      spacing: 8px;
      padding: 8px;
    }

    inputbar {
      children: [ prompt, entry ];
      spacing: 8px;
      padding: 10px;
      border-radius: 8px;
      background-color: @shade-bg;
      text-color: @text;
    }

    prompt {
      text-color: @selected;
    }

    entry {
      background-color: transparent;
      text-color: @text;
      placeholder: "Rechercher...";
      placeholder-color: @foreground;
    }

    listview {
      columns: 1;
      lines: 7;
      fixed-height: true;
      spacing: 4px;
      background-color: transparent;
    }

    element {
      padding: 9px 12px;
      border-radius: 8px;
      background-color: #211c27;
      text-color: #eee8f5;
    }

    element normal.normal,
    element alternate.normal,
    element normal.active,
    element alternate.active,
    element normal.urgent,
    element alternate.urgent {
      background-color: #292330;
      text-color: #eee8f5;
    }

    element selected,
    element selected.normal,
    element selected.active,
    element selected.urgent {
      background-color: #b99adf;
      text-color: #211827;
    }

    element-text {
      background-color: transparent;
      text-color: inherit;
    }
  '';

  # Met à jour le lien vers le fond d'écran avant le lancement
  home.file.".local/bin/rofi-launcher" = {
    executable = true;
    text = ''
      #!${pkgs.bash}/bin/bash
      set -euo pipefail

      preferred_output="DP-2"
      selected_wallpaper=""
      fallback_wallpaper=""

      # Récupérer le fond réellement utilisé par swaybg
      for cmdline in /proc/[0-9]*/cmdline; do
        [[ -r "$cmdline" ]] || continue

        output=""
        image=""
        previous=""
        first=1
        valid=1

        while IFS= read -r -d $'\0' arg; do
          if (( first )); then
            first=0
            if [[ "$(basename "$arg")" != "swaybg" ]]; then
              valid=0
              break
            fi
            continue
          fi

          case "$previous" in
            -o) output="$arg" ;;
            -i) image="$arg" ;;
          esac

          previous="$arg"
        done < "$cmdline"

        (( valid )) || continue
        [[ -n "$image" && -f "$image" ]] || continue

        if [[ "$output" == "$preferred_output" ]]; then
          selected_wallpaper="$image"
          break
        elif [[ -z "$output" && -z "$fallback_wallpaper" ]]; then
          fallback_wallpaper="$image"
        fi
      done

      # Secours : processus sans sortie précisée, puis fichier d'état
      if [[ -z "$selected_wallpaper" ]]; then
        if [[ -n "$fallback_wallpaper" ]]; then
          selected_wallpaper="$fallback_wallpaper"
        else
          wallpaper_file="$HOME/.local/state/mango/wallpaper"
          if [[ -r "$wallpaper_file" ]]; then
            selected_wallpaper="$(<"$wallpaper_file")"
          fi
        fi
      fi

      # Générer l'aperçu panoramique
      if [[ -n "$selected_wallpaper" && -f "$selected_wallpaper" ]]; then
        mkdir -p "$HOME/.cache"
        ${pkgs.imagemagick}/bin/magick "$selected_wallpaper" \
          -auto-orient -resize '1920x300^' \
          -gravity center -extent 1920x300 \
          "$HOME/.cache/rofi-wallpaper-preview.png"
      fi

      exec ${pkgs.rofi}/bin/rofi -show drun "$@"
'';
  };

  # Sélecteur de partage d'écran
  xdg.configFile."xdg-desktop-portal-wlr/mango".text = ''
    [screencast]
    chooser_type=dmenu
    chooser_cmd=${pkgs.rofi}/bin/rofi -dmenu -config /home/lain/.config/rofi/dmenu.rasi -i -no-custom -p "Partager écran"
  '';
}
