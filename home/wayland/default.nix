{ config, pkgs, ... }: {

  imports = [
    ./hypridle.nix
    ./waybar.nix
    ./vicinae.nix
    ./hyprland.nix
    ./hyprlock.nix
    ./hyprpaper.nix
    ../services/swaync.nix
    ../services/swayosd.nix
  ];

  # environment.variables = { NIXOS_OZONE_WL = "1"; };

  home.packages = with pkgs; [

    #wayland
    cliphist
    grim
    imv
    rofi
    slurp
    wf-recorder
    wl-clipboard

  ];

}
