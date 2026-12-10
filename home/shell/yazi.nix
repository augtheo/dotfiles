{ config, pkgs, ... }:
let
  themeFile = builtins.fetchurl {
    url = "https://raw.githubusercontent.com/catppuccin/yazi/main/themes/mocha/catppuccin-mocha-green.toml";
    sha256 = "0glrl757qq4mwakv5r5h93g35q28j4k9b7539wj5a7xlj09ii5l9";
  };
  theme = builtins.fromTOML (builtins.readFile themeFile) // {
    status = {
      separator_close = "";
      separator_open = "";
    };
  };
  yaziPlugins = pkgs.fetchFromGitHub {
    owner = "yazi-rs";
    repo = "plugins";
    rev = "main";
    sha256 = "sha256-mrQq3r1dzM3DmEyke8CvSLbacgLQ4tNiqYHCOyXaqp0=";
  };
in
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "yy";
    theme = theme;
    plugins = {
      full-border = "${yaziPlugins}/full-border.yazi";
    };
    initLua = ''
      require("full-border"):setup {
        type = ui.Border.PLAIN,
      }
    '';
  };
}
