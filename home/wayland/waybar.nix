{
  config,
  lib,
  pkgs,
  theme,
  ...
}:
let
  c = theme.css;
  pulsemixer = lib.getExe pkgs.pulsemixer;
  swaync-client = lib.getExe' config.services.swaync.package "swaync-client";
in
{
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings.mainBar = {
      position = "top";
      layer = "top";

      modules-left = [
        "clock"
        "hyprland/workspaces"
      ];

      modules-right = [
        "privacy"
        "custom/webcam"
        "tray"
        "idle_inhibitor"
        "pulseaudio"
        "network"
        "battery"
        "custom/swaync"
      ];

      battery = {
        interval = 5;
        format = "{icon} {capacity}%";
        format-charging = "󰂄 {capacity}%";
        format-warning = "Low {capacity}%";
        states = {
          warning = 20;
        };
        tooltip = false;
        format-icons = [
          "󰁺"
          "󰁼"
          "󰁿"
          "󰁹"
        ];
      };

      clock = {
        format = "{:%I:%M %p}";
        format-alt = "{:%a %b %d, %G}";
        tooltip-format = "<tt><small>{calendar}</small></tt>";
        actions = {
          on-click-right = "mode";
        };
        calendar = {
          mode = "month";
          mode-mon-col = 3;
          weeks-pos = "right";
          on-scroll = 1;
          on-click-right = "mode";
          format = {
            months = "<span color='${c.rosewater}'><b>{}</b></span>";
            days = "<span color='${c.text}'><b>{}</b></span>";
            weeks = "<span color='${c.accent}'><b>W{}</b></span>";
            weekdays = "<span color='${c.green}'><b>{}</b></span>";
            today = "<span color='${c.teal}'><b><u>{}</u></b></span>";
          };
        };
        interval = 60;
      };

      "hyprland/workspaces" = {
        disable-scroll = true;
        format = "{icon}";
        on-click = "activate";
        format-icons = {
          "1" = "1";
          "2" = "2";
          "3" = "3";
          "4" = "4";
          "5" = "5";
          "6" = "6";
          "7" = "7";
          "8" = "8";
          "9" = "9";
          urgent = "";
          default = "";
          sort-by-number = true;
        };
      };

      network = {
        format-icons = [
          "󰤯 "
          "󰤟 "
          "󰤢 "
          "󰤥 "
          "󰤨 "
        ];
        interval = 5;
        format-wifi = "{icon} {essid}";
        format-disconnected = "󰤫";
        format-ethernet = "󰈀 {ipaddr}";
        format-linked = "󰈀 {ifname}";
        format-disabled = "󰖪 Disabled";
        tooltip = false;
        on-click = "${lib.getExe config.services.vicinae.package} vicinae://extensions/dagimg-dot/wifi-commander";
        max-length = 14;
      };

      tray = {
        icon-size = 16;
        spacing = 8;
      };

      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰸈 {volume}%";
        format-icons = {
          headphone = "󰋎";
          hands-free = "󰋐";
          headset = "󰋎";
          phone = "";
          portable = "";
          car = "";
          default = [
            "󰕿"
            "󰖀"
            "󰕾"
          ];
        };
        scroll-step = 5.0;
        on-click = "${pulsemixer} --toggle-mute";
        on-click-right = "${lib.getExe config.programs.kitty.package} -e ${pulsemixer}";
        smooth-scrolling-threshold = 1;
        tooltip = false;
      };

      privacy = {
        icon-spacing = 6;
        icon-size = 14;
        transition-duration = 250;
        modules = [
          {
            type = "screenshare";
            tooltip = false;
          }
          {
            type = "audio-in";
            tooltip = false;
          }
        ];
      };

      "custom/webcam" = {
        exec = "${lib.getExe pkgs.perl} ${./waybar/scripts/webcam-active}";
        interval = 2;
        format = "{}";
        tooltip = false;
      };

      idle_inhibitor = {
        format = "{icon}";
        tooltip = false;
        format-icons = {
          activated = "󰅶";
          deactivated = "󰛊";
        };
      };

      "custom/swaync" = {
        tooltip = false;
        format = "{icon}";
        format-icons = {
          notification = "󱅫";
          none = "󰂚";
          dnd-notification = "󰂛";
          dnd-none = "󰂛";
          inhibited-notification = "󱅫";
          inhibited-none = "󰂚";
          dnd-inhibited-notification = "󰂛";
          dnd-inhibited-none = "󰂛";
        };
        return-type = "json";
        exec = "${swaync-client} -swb";
        on-click = "${swaync-client} -t -sw";
        on-click-right = "${swaync-client} -d -sw";
        escape = true;
      };
    };

    style = ''
      @define-color crust ${c.crust};
      @define-color mantle ${c.mantle};
      @define-color surface0 ${c.surface0};
      @define-color mauve ${c.mauve};
      @define-color peach ${c.peach};
      @define-color green ${c.green};
      @define-color blue ${c.blue};
      @define-color red ${c.red};
      @define-color text ${c.text};

      * {
        border: none;
        border-radius: 0;
        font-family: "${theme.fontName}";
        font-weight: bold;
      }

      window#waybar {
        background-color: @mantle;
      }

      /* right side: plain text, no boxes */
      #privacy,
      #custom-webcam,
      #tray,
      #idle_inhibitor,
      #pulseaudio,
      #network,
      #battery,
      #custom-swaync {
        color: @text;
        padding: 0 8px;
      }

      /* last module: extra right padding so it isn't flush against the screen edge */
      #custom-swaync {
        padding-right: 14px;
      }

      #idle_inhibitor.activated {
        color: @peach;
      }

      #custom-webcam.empty {
        padding: 0;
      }

      #tray > .passive {
        -gtk-icon-effect: dim;
      }

      #tray > .needs-attention {
        -gtk-icon-effect: highlight;
      }

      /* left side */
      #workspaces {
        background-color: @surface0;
        margin: 6px 0 6px 6px;
      }

      #workspaces button {
        color: @text;
        padding: 0 6px;
      }

      #workspaces button:hover {
        color: @crust;
        background-color: @peach;
      }

      #workspaces button.active {
        color: @crust;
        background-color: @green;
      }

      #clock {
        color: @blue;
        padding: 0 10px;
      }
    '';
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
