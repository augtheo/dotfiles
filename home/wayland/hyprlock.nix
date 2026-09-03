{
  config,
  inputs,
  pkgs,
  ...
}:
let
  font_family = "JetBrains Mono Nerd Font Mono";
  theme = import ./../../themes/mocha.nix;
  lockscreen = ./../../wallpapers/lock.jpg;
in
{
  programs.hyprlock = {
    enable = true;

    settings = theme // {

      "$accent" = "$mauve";
      "$accentAlpha" = "$mauveAlpha";

      general = {
        disable_loading_bar = true;
        hide_cursor = false;
        no_fade_in = true;
      };

      background = [
        {
          monitor = "";
          path = "${lockscreen}";
          blur_passes = 2;
        }
      ];

      input-field = [
        {
          monitor = "";

          size = "300, 50";

          outline_thickness = 4;

          fade_on_empty = false;
          dots_spacing = 0.2;
          dots_center = true;

          dots_size = "0.2";
          outer_color = "$accent";
          inner_color = "$surface0";
          font_color = "$text";
          placeholder_text = ''<span foreground="##$textAlpha"><i>󰌾 Logged in as </i><span foreground="##$accentAlpha">$USER</span></span>'';
          hide_input = false;
          check_color = "$accent";
          fail_color = "$red";
          fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>";
          capslock_color = "$yellow";
          position = "0, -47";
          halign = "center";
          valign = "center";
        }
      ];

      label = [
        # TIME
        {
          monitor = "";
          text = "$TIME";
          inherit font_family;
          font_size = 50;
          color = "$text";

          position = "0, 150";

          valign = "center";
          halign = "center";
        }
        # DATE
        {
          monitor = "";
          text = "cmd[update:3600000] date +'%A, %d %B %Y'";
          inherit font_family;
          font_size = 20;
          color = "$text";

          position = "0, 50";

          valign = "center";
          halign = "center";
        }
        {
          monitor = "";
          text = ''cmd[update:3600000] echo "$(mpc current)"'';
          inherit font_family;
          font_size = 20;
          color = "$text";

          position = "0, 40";

          valign = "bottom";
          halign = "center";
        }
      ];
    };
  };
}
