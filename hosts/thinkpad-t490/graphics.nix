{ ... }:

{
  # ThinkPad T490 (Intel UHD 620) : accélération graphique, pas de NVIDIA.
  services.xserver.videoDrivers = [ "modesetting" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
