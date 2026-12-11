{ ... }:

{
  # Intel AX210 : Bluetooth classique (BR/EDR) + Bluetooth Low Energy (BLE).
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;

      settings = {
        General = {
          # Autorise le ré-appairage d'un appareil déjà connu
          # (utile quand la manette a été appairée ailleurs entre-temps).
          JustWorksRepairing = "always";
          Class = "0x000100";

          # Dual = BR/EDR + BLE. Obligatoire pour les manettes Xbox Series,
          # qui ne parlent qu'en BLE.
          ControllerMode = "dual";

          # Confidentialité Bluetooth (adresses BLE privées).
          Privacy = "device";

          # Connexions entrantes plus rapides.
          FastConnectable = true;

          # Fonctions BlueZ expérimentales, notamment la remontée de batterie
          # des périphériques BLE (manette Xbox Series).
          Experimental = true;
        };

        Policy = {
          AutoEnable = true;
        };

        # Les manettes Xbox Series (BLE) annoncent mal leurs paramètres de
        # connexion, ce qui provoque des inputs saccadés ou des boutons perdus.
        # Valeurs recommandées par xpadneo : 7..9 x 1,25 ms (~8,75..11,25 ms).
        LE = {
          MinConnectionInterval = 7;
          MaxConnectionInterval = 9;
          ConnectionLatency = 0;
          ConnectionSupervisionTimeout = 200;
        };
      };
    };

    # Périphériques d'entrée virtuels (Steam Input, xone, input-remapper...).
    uinput.enable = true;

    # Pilote avancé pour les manettes Xbox One / Series en Bluetooth :
    # rumble principal + gâchettes, boutons Share/paddles, niveau de batterie.
    xpadneo = {
      enable = true;

      settings = {
        # Mode haute précision pour Wine/Proton/Steam Input : le noyau ne
        # rajoute plus sa propre deadzone, le jeu/Steam gère la sienne.
        # Si de vieux jeux SDL montrent une dérive des sticks, repasser à 0.
        disable_deadzones = 1;
      };
    };
  };

  # uhid est nécessaire à BlueZ pour exposer les manettes BLE
  # (HID over GATT). xpadneo le charge normalement via softdep, on le rend
  # explicite pour ne pas dépendre de l'ordre de chargement.
  boot.kernelModules = [ "uhid" ];

  # Règles udev officielles de xpadneo, absentes du module NixOS :
  #  - force le rebind de la manette vers xpadneo au lieu de hid-microsoft ;
  #  - donne l'accès à la session utilisateur (uaccess) ;
  #  - masque hidraw pour éviter que Steam/SDL utilisent de mauvais mappings.
  services.udev.extraRules = ''
    # Marque les appareils supportés par xpadneo.
    ACTION=="bind", SUBSYSTEM=="hid", KERNEL=="0005:045E:*", KERNEL=="*:02FD.*|*:02E0.*|*:0B05.*|*:0B13.*|*:0B20.*|*:0B22.*|*:0B4F.*", ENV{ID_XPADNEO_SUPPORTED}="1"
    ACTION=="bind", SUBSYSTEM=="hid", KERNEL=="0003:045E:0B4E.*", ENV{ID_XPADNEO_SUPPORTED}="1"
    ACTION=="bind", SUBSYSTEM=="hid", KERNEL=="0005:0B05:1ABD.*", ENV{ID_XPADNEO_SUPPORTED}="1"

    # Rebinde le pilote vers xpadneo.
    ACTION=="bind", SUBSYSTEM=="hid", DRIVER!="xpadneo", ENV{ID_XPADNEO_SUPPORTED}=="1", TEST!="/sys/bus/hid/drivers/xpadneo/%k", ATTR{driver/unbind}="%k", ATTR{[drivers/hid:xpadneo]bind}="%k"

    # Accès utilisateur + libinput doit ignorer la manette.
    ACTION!="remove", DRIVERS=="xpadneo", SUBSYSTEM=="input", ENV{ID_INPUT_JOYSTICK}=="1", TAG+="uaccess", MODE="0664", ENV{LIBINPUT_IGNORE_DEVICE}="1"

    # Coupe hidraw pour les appareils xpadneo.
    ACTION!="remove", SUBSYSTEM=="hidraw", IMPORT{parent}="ID_XPADNEO_SUPPORTED"
    ACTION!="remove", SUBSYSTEM=="hidraw", ENV{ID_XPADNEO_SUPPORTED}=="1", MODE:="0000", TAG-="uaccess"
    ACTION!="remove", DRIVERS=="xpadneo", SUBSYSTEM=="hidraw", MODE:="0000", TAG-="uaccess"
  '';

  # Note : `options bluetooth disable_ertm=1` n'est plus nécessaire depuis
  # Linux 5.12 (le module NixOS xpadneo ne l'ajoute plus non plus). Le garder
  # désactivait ERTM pour TOUS les appareils Bluetooth, ce qui peut dégrader
  # d'autres périphériques.
}
