{
  config,
  lib,
  pkgs,
  ...
}:
let
  wallpaper = ./../../wallpapers/desktop.jpg;
in
{
  services.hyprpaper = {
    enable = true;

    settings = {
      splash = false;
      ipc = true;
      wallpaper = [
        {
          monitor = "";
          path = "${wallpaper}";
          fit_mode = "cover";
        }
      ];
    };
  };
}
