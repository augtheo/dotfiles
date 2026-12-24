{ pkgs, theme, ... }:
let
  c = theme.css;
in
{
  home.packages = [ pkgs.rofi ];

  xdg.configFile = {
    "rofi/picker.rasi".source = ./rofi/picker.rasi;
    "rofi/searcher.rasi".source = ./rofi/searcher.rasi;

    # rofiScreenshot also greps `background:` and `selected:` out of this file.
    "rofi/shared/colors.rasi".text = ''
      * {
          background:     ${c.bg};
          background-alt: ${c.surface};
          foreground:     ${c.text};
          selected:       ${c.blue};
          active:         ${c.green};
          urgent:         ${c.red};
      }
    '';
    "rofi/shared/fonts.rasi".text = ''
      * {
          font: "${theme.fontName} ${toString theme.fontSize}";
      }
    '';
  };
}
