{ ... }:

{
  # Éléments propres à Fsociety (desktop).

  wayland.windowManager.mango.settings.bind = [
    # Applications desktop uniquement : OBS n'est installé que ici (programs/obs.nix).
    "SUPER,o,spawn,obs"
  ];
}
