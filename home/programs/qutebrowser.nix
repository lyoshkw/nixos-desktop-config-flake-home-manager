{ pkgs, ... }:

{
  programs.qutebrowser = {
    enable = true;
    package = pkgs.qutebrowser;

    searchEngines = {
      DEFAULT = "https://noai.duckduckgo.com/?q={}";
      yt = "https://www.youtube.com/results?search_query={}";
      gh = "https://github.com/search?q={}";
      ns = "https://search.nixos.org/packages?query={}";
    };

    settings = {
      "colors.webpage.darkmode.enabled" = true;
      "colors.webpage.preferred_color_scheme" = "dark";

      "fonts.default_family" = "Libertinus Mono";
      "fonts.default_size" = "11pt";

      "tabs.position" = "top";
      "tabs.show" = "multiple";
      "tabs.background" = true;

      "content.blocking.enabled" = true;
      "content.webgl" = false;
      "content.canvas_reading" = false;
      "content.geolocation" = false;
      "content.cookies.accept" = "all";
      "content.cookies.store" = true;

      "downloads.location.directory" = "/home/lain/Téléchargements";
      "downloads.location.suggestion" = "filename";
    };

    extraConfig = ''
      config.load_autoconfig()
      config.source("matugen.py")
    '';
  };
}