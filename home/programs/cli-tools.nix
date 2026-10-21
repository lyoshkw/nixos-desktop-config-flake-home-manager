{ pkgs, ... }:

{
  home.packages = with pkgs; [
    bat
    fff
    ripgrep
    tldr
    fzf 
    fd
  ];
}
