{ ... }:

{
  # Touhou passe par Heroic + GE-Proton (installé dans Steam), et le reste
  # par Steam natif : ni émulateurs ni Wine/Winetricks sur le ThinkPad.
  my.gaming = {
    emulators.enable = false;
    wine.enable = false;
  };
}
