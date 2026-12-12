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
    ];

    # `hardware.i2c.enable` (pile desktop) charge déjà i2c-dev.
    kernelPackages = pkgs.linuxPackages_latest;
  };
}
