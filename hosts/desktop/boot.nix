{ pkgs, ... }:

{
  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
        editor = false;
        consoleMode = "max";
      };

      efi.canTouchEfiVariables = true;

      timeout = 3;
    };

    consoleLogLevel = 3;

    kernelParams = [
      "quiet"
      "splash"
    ];

    plymouth = {
      enable = true;
      theme = "nixos-bgrt";
      themePackages = [
        pkgs.nixos-bgrt-plymouth
      ];
    };

    kernelModules = [
      "i2c-dev"
    ];

    kernelPackages = pkgs.linuxPackages_latest;
  };

  services.displayManager.ly.enable = true;
}
