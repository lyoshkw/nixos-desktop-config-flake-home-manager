{ ... }:

{
  programs = {
    fish.enable = true;

    mtr.enable = true;

    mango = {
      enable = true;
      addLoginEntry = true;
    };

    nh = {
      enable = true;

      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };

      flake = "/etc/nixos";
    };
  };

  # Profil Tailscale réutilisable (voir modules/tailscale.nix).
  my.tailscale = {
    enable = true;
    operator = "lain";
    useRoutingFeatures = "client";
    acceptRoutes = true;
    acceptDns = true;
    # Automatisation complète (optionnel) : décommenter après avoir créé le secret sops.
    # authKeyFile = config.sops.secrets."tailscale-authkey".path;
  };

  services = {
    lact.enable = true;

    gvfs.enable = true;

    avahi.enable = true;
  };

  hardware.i2c.enable = true;

  security.pam.services.swaylock = { };
}
