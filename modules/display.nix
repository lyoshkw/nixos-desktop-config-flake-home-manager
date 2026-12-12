# Caractéristiques de l'écran, partagées avec Home Manager via `osConfig`.
# Les valeurs par défaut correspondent au desktop (Fsociety) ; chaque hôte
# peut les surcharger (voir hosts/thinkpad-t490/graphics.nix).
{ lib, ... }:

{
  options.my = {
    primaryMonitor = lib.mkOption {
      type = lib.types.str;
      default = "DP-2";
      description = "Sortie principale utilisée par Matugen et swaylock.";
    };

    mangoMonitorRules = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "name:^DP-2$,width:1920,height:1080,refresh:143.981,x:0,y:0,scale:1,primary:1"
        "name:^HDMI-A-1$,width:1920,height:1080,refresh:60,x:1920,y:0,scale:1"
      ];
      description = "Règles de moniteurs MangoWC.";
    };

    # Disposition clavier. Le desktop a un clavier QWERTY physique (us) ;
    # le ThinkPad un clavier AZERTY (fr), surchargé dans son host.
    keyboard = {
      layout = lib.mkOption {
        type = lib.types.str;
        default = "us";
        description = "Disposition XKB / clavier MangoWC (ex. « us », « fr »).";
      };

      consoleKeyMap = lib.mkOption {
        type = lib.types.str;
        default = "us";
        description = "Keymap de la console virtuelle / du greeter (ex. « us », « fr »).";
      };
    };
  };
}
