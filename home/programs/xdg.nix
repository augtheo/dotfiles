{
  config,
  lib,
  pkgs,
  ...
}:
let
  # A store-path symlink that fails the build if the theme doesn't ship the file,
  # instead of leaving a dangling link.
  gtk4File =
    file:
    let
      src = "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/${file}";
    in
    pkgs.runCommand "gtk4-${file}" { } ''
      test -e "${src}" || { echo "missing ${src}" >&2; exit 1; }
      ln -s "${src}" "$out"
    '';
in
{
  xdg = {
    enable = true;
    desktopEntries = {
      firefox-private = {
        name = "Firefox Private";
        genericName = "Private Web Browser";
        exec = "${lib.getExe config.programs.firefox.finalPackage} --private-window %u";
        terminal = false;
        icon = "firefox";
        categories = [
          "Application"
          "Network"
          "WebBrowser"
        ];
        mimeType = [
          "text/html"
          "text/xml"
        ];
      };
    };

    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      config = {
        common.default = [ "gtk" ];
        hyprland.default = [
          "gtk"
          "hyprland"
        ];
      };

      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-hyprland
      ];
    };

    configFile = {
      "gtk-4.0/assets".source = gtk4File "assets";
      "gtk-4.0/gtk.css".source = gtk4File "gtk.css";
      "gtk-4.0/gtk-dark.css".source = gtk4File "gtk-dark.css";
    };
  };
}
