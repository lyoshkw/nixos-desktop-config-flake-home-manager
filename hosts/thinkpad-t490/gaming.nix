# Déclencheur: gaming commun (voir modules/gaming.nix).
# Commenter l'import dans flake.nix/host si ce laptop n'est pas pour le jeu.
{ ... }: { imports = [ ../../modules/gaming.nix ]; }
