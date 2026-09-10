{ config, pkgs, ... }:
let
  lain-sddm-theme = pkgs.stdenvNoCC.mkDerivation {
    pname = "lain-sddm-theme";
    version = "unstable";
    src = pkgs.fetchFromGitHub {
      owner = "Yangmoooo";
      repo = "lain-sddm-theme";
      rev = "master";
      sha256 = "0xnfhq1i68vp6nlvmmvvn4rqag5k9ccn43pb939az3mrs23ykjzp";
    };
    installPhase = ''
      mkdir -p $out/share/sddm/themes/lain-sddm-theme
      cp -r $src/* $out/share/sddm/themes/lain-sddm-theme/
    '';
  };
in
{
  # Thème SDDM Lain
  services.displayManager.sddm = {
    enable = true;
    theme = "lain-sddm-theme";
    extraPackages = [ lain-sddm-theme pkgs.kdePackages.qtmultimedia ];
  };
  environment.systemPackages = [ lain-sddm-theme ];
}
