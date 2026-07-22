{ config, pkgs, ... }:
let
  themeFile = builtins.fetchurl {
    url =
      "https://raw.githubusercontent.com/catppuccin/yazi/main/themes/mocha/catppuccin-mocha-green.toml";
    sha256 = "1xpnjvwjxmwi3hrhr7870zidacvq7lc6dq9i25rhhr20h5zc2qyx";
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
