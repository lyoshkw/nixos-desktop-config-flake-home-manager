{ pkgs, ... }:
{
  programs.fish.enable = true;

  users.users."lain" = {
    isNormalUser = true;
    description = "Lain";
    extraGroups = [
      "networkmanager"
      "wheel"
      "uinput"
      "video"
    ];
    shell = pkgs.fish;

  };
}
