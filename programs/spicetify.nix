{ lib, pkgs, inputs, ... }:
let spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.system};
in {

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [ "spotify" ];

  # import the flake's module for your system
  imports = [ inputs.spicetify-nix.homeManagerModules.default ];

  # configure spicetify :)
  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.text;
    colorScheme = "CatppuccinMocha";

    enabledExtensions = with spicePkgs.extensions; [
      addToQueueTop
      fullAppDisplay
      hidePodcasts
      keyboardShortcut
      shuffle # shuffle+ (special characters are sanitized out of ext names)
    ];
  };
}
