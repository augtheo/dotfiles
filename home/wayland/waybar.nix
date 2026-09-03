{
  config,
  lib,
  ...
}: {
  programs.waybar = {
    enable = true;
    systemd.enable = true;
  };

  # Config lives in ./waybar/ as plain files, linked out-of-store so you can edit
  # them freely and reload with `killall -SIGUSR2 waybar` (no rebuild needed).
  # Revert to the nix-managed version via git history of this file.
  xdg.configFile = {
    "waybar/config.jsonc".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/projects/dotfiles/home/wayland/waybar/config.jsonc";
    "waybar/style.css".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/projects/dotfiles/home/wayland/waybar/style.css";
    "waybar/scripts/webcam-active" = {
      source = ./waybar/scripts/webcam-active;
      executable = true;
    };
  };

  # waybar 0.15.0's package ships its privacy-module SVGs nowhere, so GTK finds
  # nothing and the indicator renders invisible. Install them into the hicolor
  # user dir ourselves.
  xdg.dataFile = {
    "icons/hicolor/scalable/apps/waybar-privacy-audio-input-symbolic.svg".source =
      ./waybar/icons/waybar-privacy-audio-input-symbolic.svg;
    "icons/hicolor/scalable/apps/waybar-privacy-audio-output-symbolic.svg".source =
      ./waybar/icons/waybar-privacy-audio-output-symbolic.svg;
    "icons/hicolor/scalable/apps/waybar-privacy-screen-share-symbolic.svg".source =
      ./waybar/icons/waybar-privacy-screen-share-symbolic.svg;
  };
}
