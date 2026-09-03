{ pkgs, ... }:
let
  theme = (import ./../../themes/mocha.nix) { };
in
{
  programs.kitty = {
    enable = true;

    themeFile = "Catppuccin-Mocha";

    font = {
      name = theme.fontName;
      size = theme.fontSize;
    };
    shellIntegration = {
      mode = "no-cursor";
    };

    settings = {

      macos_option_as_alt = "both";
      confirm_os_window_close = 0;
      window_padding_width = 2;
      enable_audio_bell = false;

      ## Tabs
      tab_title_template = "{index}: {'/'.join(title.split('/')[-2:])}";
      # tab_title_template =
      #   "{index}:{f'{title[:6]}…{title[-6:]}' if len(title) > 25 else title}";
      active_tab_title_template = "{index}: {'/'.join(title.split('/')[-2:])}";
      active_tab_font_style = "normal";
      inactive_tab_font_style = "normal";
      tab_bar_style = "powerline";
      tab_powerline_style = "slanted";
    };

    keybindings = {
      ## Tabs
      "alt+1" = "goto_tab 1";
      "alt+2" = "goto_tab 2";
      "alt+3" = "goto_tab 3";
      "alt+4" = "goto_tab 4";
      "alt+5" = "goto_tab 5";
      "alt+6" = "goto_tab 6";
      "alt+7" = "goto_tab 7";
      "alt+8" = "goto_tab 8";
      "alt+9" = "goto_tab 9";

      ## Unbind
      "ctrl+shift+left" = "no_op";
      "ctrl+shift+right" = "no_op";
    };
  };
}
