{ pkgs, lib, ... }:

let theme = import ./../../themes/mocha.nix;
in {
  wayland.windowManager.hyprland = {
    enable = true;
    systemd = {
      variables = [ "--all" ];
      extraCommands = [
        "systemctl --user stop graphical-session.target"
        "systemctl --user start hyprland-session.target"
      ];
    };
    settings = theme // {
      "$mainMod" = "SUPER";

      exec-once = [
        "hyprpaper"
        "wl-paste --watch cliphist store"
        # "${pkgs.hyprpanel}/bin/hyprpanel"
      ];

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

        # drop_shadow = true;
        # shadow_ignore_window = true;
        # shadow_offset = "0 15";
        # shadow_range = 100;
        # shadow_render_power = 2;
        # shadow_scale = 0.97;
        # "col.shadow" = "$surface2";
      };

      gestures = {
        # See https://wiki.hyprland.org/Configuring/Variables/ for more
        workspace_swipe = "on";
      };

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
          , switch:off:Lid Switch,exec,hyprctl keyword monitor "eDP-1, 3840x2160@60, auto, 2"''
      ];
      bind = [
        #Rofi bindings
        "$mainMod, W, exec, rofiWallpaper"
        "$mainMod, R, exec, rofiRunner"
        "$mainMod, X, exec, rofiPowerMenu"
        "$mainMod, B, exec, rofiBluetooth"
        "$mainMod, M, exec, rofiMpd"
        "$mainMod, N, exec, rofiNetwork"
        "$mainMod, A, exec, rofiScreenshot"
        "$mainMod, V, exec, rofiClipboard"

        #Hyprland

        "$mainMod       , RETURN, exec       , kitty"
        "$mainMod       , C     , killactive , "
        "$mainMod SHIFT , Q     , exit       , "
        "$mainMod SHIFT , R     , exec       , hyprctl reload"
        "$mainMod       , E     , exec       , ranger"
        "$mainMod       , F     , fullscreen , 0"
        "$mainMod       , F     , exec       , $notifycmd 'Fullscreen Mode'"

        # Move focus with mainMod + arrow keys
        "$mainMod, H, movefocus, l"
        "$mainMod, L, movefocus, r"
        "$mainMod, J, movefocus, u"
        "$mainMod, K, movefocus, d"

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

        # Move active window towards given direction
        "$mainMod SHIFT, H,  movewindow, l"
        "$mainMod SHIFT, L,  movewindow, r"
        "$mainMod SHIFT, J,  movewindow, u"
        "$mainMod SHIFT, K,  movewindow, d"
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
        # backlight
        # ", XF86MonBrightnessUp, exec, brillo -q -u 300000 -A 5"
        # ", XF86MonBrightnessDown, exec, brillo -q -u 300000 -U 5"
      ];
      layerrule = [ "blur, waybar" ];
      windowrulev2 = [

        # idle inhibit while watching videos
        "idleinhibit focus, class:^(mpv)$"
        "idleinhibit focus, class:^(firefox)$, title:^(.*YouTube.*)$"
        "idleinhibit fullscreen, class:^(firefox)$"

        "dimaround, class:^(xdg-desktop-portal-gtk)$"
      ];
    };
  };
}
