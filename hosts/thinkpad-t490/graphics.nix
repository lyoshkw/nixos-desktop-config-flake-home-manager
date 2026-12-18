{ ... }:

{
  # ThinkPad T490 (Intel UHD 620) : accélération graphique, pas de NVIDIA.
  services.xserver.videoDrivers = [ "modesetting" ];

  # Écran interne du portable (le desktop utilise DP-2 + HDMI-A-1).
  my.primaryMonitor = "eDP-1";
  my.mangoMonitorRules = [
    "name:^eDP-1$,scale:1,primary:1"
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
