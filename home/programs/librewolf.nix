{ ... }:

{
  programs.librewolf = {
    enable = true;

    languagePacks = [ "fr" ];

    profiles.default = {
      isDefault = true;

      settings = {
        "intl.locale.requested" = "fr,en-US";
        "intl.accept_languages" = "fr-fr, fr, en-us, en";
        "spellchecker.dictionary" = "fr-moderne";
      };
    };
  };
}