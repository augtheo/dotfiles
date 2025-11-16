{ config, pkgs, ... }: {

  imports = [
    ./hypridle.nix
    # ./waybar.nix
    ./vicinae.nix
    ./hyprland.nix
    ./hyprlock.nix
    ./hyprpaper.nix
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
