{ config, pkgs, ... }:
let
  themeFile = builtins.fetchurl {
    url = "https://raw.githubusercontent.com/catppuccin/yazi/main/themes/mocha/catppuccin-mocha-green.toml";
    sha256 = "1xpnjvwjxmwi3hrhr7870zidacvq7lc6dq9i25rhhr20h5zc2qyx";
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
