{ config, lib, pkgs, ... }: {
  services.hyprpaper = {
    enable = true;

    settings = {
      preload = [ "~/pictures/wallpapers/catppuccin/cat-leaves.png" ];
      wallpaper = [ ",~/pictures/wallpapers/catppuccin/cat-leaves.png" ];
    };
  };
}
