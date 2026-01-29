{ config, pkgs, ... }:
let
  themeFile = builtins.fetchurl {
    url =
      "https://raw.githubusercontent.com/catppuccin/yazi/main/themes/mocha/catppuccin-mocha-green.toml";
    sha256 = "09rl2hl4llym8bxmmvj5nnhkyhrh4a9zq231i44b2cb0vpqr7qbf";
  };
  theme = builtins.fromTOML (builtins.readFile themeFile) // {
    status = {
      separator_close = "";
      separator_open = "";
    };
  };
in {
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    theme = theme;
  };
}

