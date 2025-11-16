{ pkgs, lib, ... }:

let theme = import ./../../themes/mocha.nix;
in {
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false;
    settings = theme // {
      "$mainMod" = "SUPER";

      exec-once = [ "wl-paste --watch cliphist store" ];

      monitor = [ "eDP-1, preferred, auto,1.5" ];

      general = {
        gaps_in = 4;
        gaps_out = 8;
        border_size = 2;
        "col.active_border" = "$mauve $sky 45deg";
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
      gesture = "4, horizontal, workspace,";

      # gestures = {
      #   # See https://wiki.hyprland.org/Configuring/Variables/ for more
      #   workspace_swipe = "on";
      # };

      misc = {
        disable_hyprland_logo = true;
        force_default_wallpaper = 0;
      };

      input = {
        kb_layout = "us";
        follow_mouse = 1;
        accel_profile = "flat";

        kb_options = "ctrl:nocaps";
        touchpad = { natural_scroll = "yes"; };
      };
      binds = {
        allow_workspace_cycles = true;

      };

      bindm = [
        "$mainMod, mouse:272, movewindow"
        "$mainMod, mouse:273, resizewindow"
      ];
      bindl = [
        '', switch:on:Lid Switch,exec,hyprctl keyword monitor "eDP-1, disable"''
        ''
          , switch:off:Lid Switch,exec,hyprctl keyword monitor "eDP-1, auto, auto, 2"''
      ];
      bind = [
        # Vicinae bindings
        "$mainMod, SPACE, exec, vicinae toggle"
        "$mainMod, V, exec, vicinae vicinae://extensions/vicinae/clipboard/history"

        #Rofi bindings
        "$mainMod, W, exec, rofiWallpaper"
        "$mainMod, R, exec, rofiRunner"
        "$mainMod, X, exec, rofiPowerMenu"

        "$mainMod, M, togglespecialworkspace, music"
        "$mainMod, B, togglespecialworkspace, bluetooth"

        "$mainMod, N, exec, rofiNetwork"
        "$mainMod, A, exec, rofiScreenshot"
        # "$mainMod, V, exec, rofiClipboard"

        #Hyprland

        "$mainMod       , RETURN, exec       , kitty"
        "$mainMod       , C     , killactive , "
        "$mainMod SHIFT , Q     , exit       , "
        "$mainMod SHIFT , R     , exec       , hyprctl reload"
        # "$mainMod       , E     , exec       , ranger"
        "$mainMod       , F     , fullscreen , 0"
        "$mainMod       , F     , exec       , $notifycmd 'Fullscreen Mode'"

        # Move focus with mainMod + arrow keys
        "$mainMod, H, movefocus, l"
        "$mainMod, L, movefocus, r"
        "$mainMod, J, movefocus, u"
        "$mainMod, K, movefocus, d"

        # Move active window towards given direction
        "$mainMod SHIFT, H,  movewindow, l"
        "$mainMod SHIFT, L,  movewindow, r"
        "$mainMod SHIFT, J,  movewindow, u"
        "$mainMod SHIFT, K,  movewindow, d"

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
        "special:music, on-created-empty:[float; center; size 75% 75%] kitty --class panel -e ${
          lib.getExe pkgs.rmpc
        }"
        "special:bluetooth, on-created-empty:[float; center; size 75% 75%] kitty --class panel -e ${
          lib.getExe pkgs.bluetui
        }"
      ];

      bindle = [

        # TODO: Make brightness adjustable for external monitors
        ", XF86MonBrightnessDown, exec, ${
          lib.getExe pkgs.brightnessctl
        } set 20-"
        ", XF86MonBrightnessUp, exec, ${lib.getExe pkgs.brightnessctl} set 20+"

        ", XF86AudioPause, exec, ${lib.getExe pkgs.playerctl} pause"
        ", XF86AudioPlay, exec, ${lib.getExe pkgs.playerctl} play"

        ", XF86AudioLowerVolume, exec, ${
          lib.getExe' pkgs.wireplumber "wpctl"
        } set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86AudioRaiseVolume, exec, ${
          lib.getExe' pkgs.wireplumber "wpctl"
        } set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"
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
          animation = "slide";
          "match:namespace" = "notifications";
        }
      ];
      # layerrule = [
      #   "blur, waybar"
      #   "animation slide, rofi"
      #   "animation slide, notifications"
      #
      # ];
      windowrulev2 = [

        # idle inhibit while watching videos
        "idleinhibit focus, class:^(mpv)$"
        "idleinhibit focus, class:^(firefox)$, title:^(.*YouTube.*)$"
        "idleinhibit fullscreen, class:^(firefox)$"

      ];
    };
  };
}
