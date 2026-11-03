{
  config,
  lib,
  pkgs,
  ...
}:

{
  boot.blacklistedKernelModules = [ "nouveau" ];

  boot.kernelParams = [
    "nvidia_drm.fbdev=1"
  ];

  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_drm"
    "nvidia_uvm"
  ];

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

hardware.nvidia = {
  modesetting.enable = true;
  open = true;
  package = config.boot.kernelPackages.nvidiaPackages.bleeding_edge;
  powerManagement.enable = false;
  nvidiaPersistenced = true;
  nvidiaSettings = true;

  moduleParams = {
    nvidia = {
      NVreg_RegistryDwords = "RMUseSwI2c=0x01;RMI2cSpeed=100";
    };
  };
};

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };

  environment.systemPackages = [
    pkgs.nvidia-vaapi-driver
    pkgs.vulkan-tools
    pkgs.mesa-demos
  ];
}
