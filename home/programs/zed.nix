{
  programs.zed-editor = {
    enable = true;

    # Réglages gérés par Nix : plus de dérive entre la config et le dépôt.
    mutableUserSettings = false;

    userSettings = {
      cli_default_open_behavior = "existing_window";
      collaboration_panel.button = false;
      disable_ai = true;
      markdown_preview.font_family = "Libertinus Mono";
      ui_font_family = "Liberation Mono";
      buffer_font_family = "Libertinus Mono";
      auto_update = false;

      telemetry = {
        diagnostics = false;
        metrics = false;
        anthropic_retention = false;
      };

      session.trust_all_worktrees = true;

      agent = {
        button = false;
        favorite_models = [ ];
        model_parameters = [ ];
      };

      vim_mode = true;

      icon_theme = {
        mode = "system";
        light = "Zed (Default)";
        dark = "Zed (Default)";
      };

      base_keymap = "Zed";
      ui_font_size = 16;
      buffer_font_size = 14.0;

      theme = {
        mode = "system";
        light = "Noctalia Light";
        dark = "Noctalia Dark";
      };
    };
  };
}
