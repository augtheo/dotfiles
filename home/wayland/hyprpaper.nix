{ config, lib, pkgs, ... }: {
  services.hyprpaper = {
    enable = true;

    settings = {
      preload = [ "/tmp/wallpaper" ];
      wallpaper = [ ",/tmp/wallpaper" ];
    };
  };
}
