{ config, pkgs, ... }:
let
  themeFile = builtins.fetchurl {
    url =
      "https://raw.githubusercontent.com/catppuccin/yazi/main/themes/mocha/catppuccin-mocha-green.toml";
    sha256 = "16smsbcn28kinz7mlmr9fmrkfd0zfw8vmdf7zp000yjwsly498p5";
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

