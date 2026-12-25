{
  config,
  pkgs,
  lib,
  theme,
  ...
}:
let
  swayosd = lib.getExe' pkgs.swayosd "swayosd-client";
  hyprctl = lib.getExe' config.wayland.windowManager.hyprland.finalPackage "hyprctl";
  vicinae = lib.getExe config.services.vicinae.package;
  kitty = lib.getExe config.programs.kitty.package;
  notify = lib.getExe' pkgs.libnotify "notify-send";
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "hyprlang";
    systemd.enable = false;
    settings = theme.hyprland // {
      "$mainMod" = "SUPER";

      exec-once = [
        "${lib.getExe' pkgs.wl-clipboard "wl-paste"} --watch ${lib.getExe pkgs.cliphist} store"
      ];

      monitor = [ "eDP-1, preferred, auto,1.5" ];

      general = {
        gaps_in = 4;
        gaps_out = 8;
        border_size = 2;
        "col.active_border" = "$accent $sky 45deg";
        "col.inactive_border" = "$surface2";

        allow_tearing = false;
        resize_on_border = true;
      };

      decoration = {
        rounding = 0;
        blur = {
          enabled = true;
          brightness = 1.0;
          contrast = 1.0;
          noise = 1.0e-2;

          vibrancy = 0.2;
          vibrancy_darkness = 0.5;

          passes = 4;
          size = 7;

          popups = true;
          popups_ignorealpha = 0.2;
        };
      };

      animations = {
        enabled = true;
        bezier = [
          "snappy, 0.05, 0.9, 0.1, 1.05"
          "easeOutExpo, 0.16, 1, 0.3, 1"
        ];
        animation = [
          "windows, 1, 3, snappy"
          "windowsOut, 1, 3, default, popin 80%"
          "border, 1, 5, default"
          "fade, 1, 3, default"
          "layers, 1, 5, snappy"
          "fadeLayers, 1, 5, snappy"
          "workspaces, 1, 3, easeOutExpo, slide"
        ];
      };

      gesture = "3, horizontal, workspace,";

      xwayland = {
        force_zero_scaling = true;
      };

      misc = {
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
        force_default_wallpaper = 0;
      };

      input = {
        kb_layout = "us";
        follow_mouse = 1;
        accel_profile = "flat";

        kb_options = "ctrl:nocaps";
        touchpad = {
          natural_scroll = "yes";
        };
      };
      binds = {
        allow_workspace_cycles = true;

      };

      bindm = [
        "$mainMod, mouse:272, movewindow"
        "$mainMod, mouse:273, resizewindow"
      ];
      bindl = [
        '', switch:on:Lid Switch,exec,${hyprctl} keyword monitor "eDP-1, disable"''
        '', switch:off:Lid Switch,exec,${hyprctl} keyword monitor "eDP-1, auto, auto, 2"''
        ", XF86AudioMute, exec, ${swayosd} --output-volume mute-toggle"
        ", XF86AudioMicMute, exec, ${swayosd} --input-volume mute-toggle"
        ", Caps_Lock, exec, ${swayosd} --caps-lock"
        ", XF86AudioNext, exec, ${lib.getExe pkgs.playerctl} next"
        ", XF86AudioPrev, exec, ${lib.getExe pkgs.playerctl} previous"
      ];
      bind = [
        # Vicinae bindings
        "$mainMod, SPACE, exec, ${vicinae} toggle"
        "$mainMod, R, exec, ${vicinae} vicinae://open?popToRoot=true"
        "$mainMod, V, exec, ${vicinae} vicinae://extensions/vicinae/clipboard/history"
        "$mainMod, B, exec, ${vicinae} vicinae://extensions/Gelei/bluetooth"
        "$mainMod, N, exec, ${vicinae} vicinae://extensions/dagimg-dot/wifi-commander"

        # SwayNC
        "$mainMod SHIFT, N, exec, ${lib.getExe' config.services.swaync.package "swaync-client"} -t -sw"

        # TODO: remove rofi (programs/rofi.nix, pkgs rofi-wallpaper + rofi-screenshot, these binds, the layerrule)
        "$mainMod, W, exec, ${lib.getExe pkgs.rofi-wallpaper}"
        "$mainMod, X, exec, ${vicinae} vicinae://extensions/vicinae/power"

        "$mainMod, M, togglespecialworkspace, music"

        "$mainMod, A, exec, ${lib.getExe pkgs.rofi-screenshot}"

        #Hyprland

        "$mainMod       , RETURN, exec       , ${kitty}"
        "$mainMod       , C     , killactive , "
        "$mainMod SHIFT , Q     , exit       , "
        "$mainMod SHIFT , R     , exec       , ${hyprctl} reload"
        # "$mainMod       , E     , exec       , ranger"
        "$mainMod       , F     , fullscreen , 0"
        "$mainMod       , F     , exec       , ${notify} 'Fullscreen Mode'"

        # Move focus with mainMod + arrow keys
        "$mainMod, H, movefocus, l"
        "$mainMod, L, movefocus, r"
        "$mainMod, J, movefocus, d"
        "$mainMod, K, movefocus, u"

        # Move active window towards given direction
        "$mainMod SHIFT, H,  movewindow, l"
        "$mainMod SHIFT, L,  movewindow, r"
        "$mainMod SHIFT, J,  movewindow, d"
        "$mainMod SHIFT, K,  movewindow, u"

        # Switch workspaces with mainMod + [0-9]
        "$mainMod, 1, workspace, 1"
        "$mainMod, 2, workspace, 2"
        "$mainMod, 3, workspace, 3"
        "$mainMod, 4, workspace, 4"
        "$mainMod, 5, workspace, 5"
        "$mainMod, 6, workspace, 6"
        "$mainMod, 7, workspace, 7"
        "$mainMod, 8, workspace, 8"
        "$mainMod, 9, workspace, 9"

        "$mainMod, TAB, workspace, previous"

        # Move active window to a workspace with mainMod + SHIFT + [0-9]
        "$mainMod SHIFT, 1, movetoworkspace, 1"
        "$mainMod SHIFT, 2, movetoworkspace, 2"
        "$mainMod SHIFT, 3, movetoworkspace, 3"
        "$mainMod SHIFT, 4, movetoworkspace, 4"
        "$mainMod SHIFT, 5, movetoworkspace, 5"
        "$mainMod SHIFT, 6, movetoworkspace, 6"
        "$mainMod SHIFT, 7, movetoworkspace, 7"
        "$mainMod SHIFT, 8, movetoworkspace, 8"
        "$mainMod SHIFT, 9, movetoworkspace, 9"

      ];
      workspace = [
        "special:music, on-created-empty:[float; center; size 75% 75%] ${kitty} --class panel -e ${lib.getExe pkgs.rmpc}"
      ];

      bindle = [

        # TODO: Make brightness adjustable for external monitors
        ", XF86MonBrightnessDown, exec, ${swayosd} --brightness lower"
        ", XF86MonBrightnessUp, exec, ${swayosd} --brightness raise"

        ", XF86AudioPause, exec, ${lib.getExe pkgs.playerctl} pause"
        ", XF86AudioPlay, exec, ${lib.getExe pkgs.playerctl} play"

        ", XF86AudioLowerVolume, exec, ${swayosd} --output-volume lower --max-volume 100"
        ", XF86AudioRaiseVolume, exec, ${swayosd} --output-volume raise --max-volume 100"
      ];

      layerrule = [
        {
          name = "vicinae-blur";
          blur = "on";
          ignore_alpha = 0;
          "match:namespace" = "vicinae";
        }
        {
          name = "vicinae-no-animation";
          no_anim = "on";
          "match:namespace" = "vicinae";
        }
        {
          name = "layerrule-1";
          blur = "on";
          "match:namespace" = "waybar";
        }
        {
          name = "layerrule-2";
          animation = "slide";
          "match:namespace" = "rofi";
        }
        {
          name = "layerrule-3";
          animation = "slide right";
          "match:namespace" = "swaync-notification-window";
        }
        {
          name = "swaync-control-center";
          animation = "slide right";
          "match:namespace" = "swaync-control-center";
        }
      ];

      windowrule = [
        "suppress_event maximize, match:class .*"
        "float on, match:title ^(Picture-in-Picture)$"
        "pin on, match:title ^(Picture-in-Picture)$"
        "float on, match:class ^(pavucontrol|org.pulseaudio.pavucontrol)$"
        "float on, match:class ^(nm-connection-editor|blueman-manager)$"
      ];
    };
  };
}
