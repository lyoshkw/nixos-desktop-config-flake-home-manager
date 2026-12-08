{ ... }:

{
  fileSystems = {
    "/home/lain/SSD230Go" = {
      device = "/dev/disk/by-uuid/0e69e05e-78b2-4a2f-92a4-de1c949a83e7";
      fsType = "ext4";
      options = [
        "defaults"
        "noatime"
        "nofail"
      ];
    };

    "/home/lain/SSDKING" = {
      device = "/dev/disk/by-uuid/5b2f198a-20c2-48e5-a3ab-4933c143a717";
      fsType = "ext4";
      options = [
        "defaults"
        "noatime"
        "nofail"
      ];
    };

    "/home/lain/HDD500Go" = {
      device = "/dev/disk/by-uuid/32d80747-62eb-4d2f-be20-7a3c4ab9ba8e";
      fsType = "ext4";
      options = [
        "defaults"
        "noatime"
        "nofail"
      ];
    };

    "/home/lain/SSD1To" = {
      device = "/dev/disk/by-uuid/fe70baf5-c616-461b-801f-4ea828f8deff";
      fsType = "ext4";
      options = [
        "defaults"
        "noatime"
        "nofail"
      ];
    };
  };
}
