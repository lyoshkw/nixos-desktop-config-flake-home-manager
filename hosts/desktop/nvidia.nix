{ config, pkgs, ... }:

{
  boot = {
    blacklistedKernelModules = [ "nouveau" ];

    kernelParams = [ "nvidia_drm.fbdev=1" ];

    initrd.kernelModules = [
      "nvidia"
      "nvidia_modeset"
      "nvidia_drm"
      "nvidia_uvm"
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      modesetting.enable = true;
      open = true;
      package = config.boot.kernelPackages.nvidiaPackages.bleeding_edge;
      powerManagement.enable = false;

      # Désactivé : sur ce système le daemon échoue au boot (« Failed to
      # query NVIDIA devices ») car /dev/nvidia* n'est pas encore exposé.
      # Sans CUDA persistant à maintenir en veille, il n'apporte rien.
      nvidiaPersistenced = false;

      nvidiaSettings = true;

      moduleParams = {
        nvidia = {
          NVreg_RegistryDwords = "RMUseSwI2c=0x01;RMI2cSpeed=100";
        };
      };
    };
  };

  environment = {
    sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      NVD_BACKEND = "direct";
    };

    systemPackages = [
      pkgs.nvidia-vaapi-driver
      pkgs.vulkan-tools
      pkgs.mesa-demos
    ];
  };
}
