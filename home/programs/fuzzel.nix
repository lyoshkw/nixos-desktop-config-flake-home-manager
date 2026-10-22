{ pkgs, ... }:

{
  home.packages = with pkgs; [
    fuzzel
  ];

  xdg.configFile."fuzzel/fuzzel.ini".text = ''
    include=~/.config/fuzzel/themes/matugen

    [main]
    font=Libertinus Mono:size=12
    prompt=❯
    icons-enabled=false
    terminal=foot
    layer=overlay
    width=45
    horizontal-pad=20
    vertical-pad=14
    inner-pad=10

    [border]
    width=2
    radius=4
  '';
}
