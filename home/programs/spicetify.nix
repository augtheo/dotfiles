{
  lib,
  pkgs,
  inputs,
  theme,
  ...
}:
let
  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{

  # import the flake's module for your system
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  # configure spicetify :)
  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.text;
    colorScheme = "Catppuccin${lib.toSentenceCase theme.flavor}";

    enabledExtensions = with spicePkgs.extensions; [
      addToQueueTop
      fullAppDisplay
      hidePodcasts
      keyboardShortcut
      shuffle # shuffle+ (special characters are sanitized out of ext names)
    ];
  };
}
