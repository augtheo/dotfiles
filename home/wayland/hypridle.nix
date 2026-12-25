{
  config,
  lib,
  pkgs,
  ...
}:
let
  timeout = 300;

  brightnessctl = lib.getExe pkgs.brightnessctl;
  hyprctl = lib.getExe' config.wayland.windowManager.hyprland.finalPackage "hyprctl";

in
{
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = lib.getExe config.programs.hyprlock.package;
        before_sleep_cmd = "${pkgs.systemd}/bin/loginctl lock-session";
      };

      listener = [
        {
          timeout = timeout - 10;
          # Save current brightness, then dim to 10%. Restore on activity.
          on-timeout = "${brightnessctl} -s set 10%";
          on-resume = "${brightnessctl} -r";
        }
        {
          inherit timeout;
          on-timeout = "${hyprctl} dispatch dpms off";
          on-resume = "${hyprctl} dispatch dpms on";
        }
      ];
    };
  };
}
