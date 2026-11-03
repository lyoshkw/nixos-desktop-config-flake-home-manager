{ pkgs, lib, ... }:

let
  yamis = pkgs.stdenvNoCC.mkDerivation {
    pname = "yamis-icon-theme";
    version = "1.0";

    src = pkgs.fetchFromGitHub {
      owner = "googIyEYES";
      repo = "YAMIS";
      rev = "main";
      hash = "sha256-KZXG5XYHhUfgDrxOXT1mS+vbmH9l0uEzfdvOo1+r1TQ=";
    };

    dontBuild = true;

    installPhase = ''
      mkdir -p "$out/share/icons"
      tar -xzf "$src/monochrome-icon-theme.tar.gz" \
        -C "$out/share/icons"
    '';
  };
in
{
  home.sessionVariables.EDITOR = "zeditor";

  home.packages = with pkgs.kdePackages; [
    dolphin
    dolphin-plugins
    kio
    kio-extras
    kio-fuse
    kio-admin
    ffmpegthumbs
    kdegraphics-thumbnailers
    kimageformats
    qtsvg
    ark
    plasma-integration
  ] ++ [ yamis ];

  home.activation.setYamisIconTheme =
  lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 \
      --file kdeglobals \
      --group Icons \
      --key Theme \
      YAMIS
  '';

  xdg.configFile."baloofilerc".text = ''
    [Basic Settings]
    Indexing-Enabled=false
  '';
}
