{ pkgs, ... }:
# Fetch the fontName variable from system/options.nix to determine which font to use.
let
  inherit (import ../system/options.nix) ui;
  fontName = ui.fontName;
in {
  programs.waybar = {
    enable = true;
    settings.mainBar = {
      position = "top";
      layer = "top";
      height = 5;
      margin-top = 0;
      margin-bottom = 0;
      margin-left = 0;
      margin-right = 0;
      modules-left = [ "custom/menu" "hyprland/workspaces" ];
      modules-center = [ "clock" ];
      modules-right = [
        "tray"
        "idle_inhibitor"
        "pulseaudio"
        "backlight"
        "bluetooth"
        "network"
        "battery"
        "custom/power"
      ];

      backlight = {
        interval = 2;
        format = "{icon} {percent}%";
        format-icons = [ "󰃞 " "󰃝 " "󰃟 " "󰃠 " ];
        on-click = "";
        on-click-middle = "";
        on-click-right = "";
        on-update = "";
        on-scroll-up = "light -A 5%";
        on-scroll-down = "light -U 5%";
        smooth-scrolling-threshold = 1;
      };

      battery = {
        format = "{icon} {capacity}%";
        format-icons = [ " " " " " " " " " " ];
        format-charging = " {capacity}%";
        format-full = "{icon}";
        format-warning = " {capacity}%";
        interval = 5;
        states = {
          high = 90;
          upper-medium = 70;
          medium = 50;
          lower-medium = 30;
          low = 10;
        };

        format-time = "{H}h{M}m";
        tooltip = true;
        tooltip-format = "{time}";
      };

      bluetooth = {
        format = "󰂯 {status}";
        format-on = "󰂯 {status}";
        format-off = "󰂲 {status}";
        format-disabled = "󰂲 {status}";
        format-connected = "󰂱 {device_alias}";
        format-connected-battery =
          "󰂱 {device_alias}  {device_battery_percentage}%";
        tooltip = true;
        tooltip-format = "{controller_alias}	{controller_address}";
        tooltip-format-connected = ''
          {controller_alias}	{controller_address}

          {device_enumerate}'';
        tooltip-format-enumerate-connected = "{device_alias}	{device_address}";
        on-click = "~/.config/hypr/scripts/rofi_bluetooth";
      };
      clock = {
        format = "{:%I:%M %p}";
        format-alt = "{:%a %b %d, %G}";
        tooltip-format = "<tt><small>{calendar}</small></tt>";
        actions = { on-click-right = "mode"; };
        calendar = {
          "mode" = "month";
          "mode-mon-col" = 3;
          "weeks-pos" = "right";
          "on-scroll" = 1;
          on-click-right = "mode";
          format = {
            months = "<span color='#f4dbd6'><b>{}</b></span>";
            days = "<span color='#cad3f5'><b>{}</b></span>";
            weeks = "<span color='#c6a0f6'><b>W{}</b></span>";
            weekdays = "<span color='#a6da95'><b>{}</b></span>";
            today = "<span color='#8bd5ca'><b><u>{}</u></b></span>";
          };
        };
      };

      "custom/menu" = {
        format = " ";
        on-click =
          "pkill rofi || ${pkgs.rofi-wayland}/bin/rofi -show drun -show-icons";
        tooltip = "false";
      };

      "custom/power" = {
        format = " ";
        tooltip = false;
        on-click = "$HOME/.config/hypr/scripts/rofi_powermenu";
      };

      idle_inhibitor = {
        format = "{icon}";
        format-icons = {
          activated = " ";
          deactivated = " ";
        };
        timeout = 60;
      };

      "hyprland/workspaces" = {
        active-only = true;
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
          urgent = " ";
          default = " ";
          sort-by-number = true;
        };
        persistent-workspaces = {
          "1" = [ ];
          "2" = [ ];
        };
      };

      network = {
        format-icons = [ "󰤯 " "󰤟 " "󰤢 " "󰤥 " "󰤨 " ];
        interval = 5;
        format-wifi = "{icon}";
        format-disconnected = "󰤫 Disconnected";
        format-disabled = "󰖪 Disabled";
        format-alt = " {bandwidthUpBits} |  {bandwidthDownBits}";
        tooltip-format = "Connected to {essid}   {ifname} via {gwaddr}";
        tooltip-format-wifi = ''
          SSID: {essid}({signalStrength}%), {frequency} MHz
          Interface: {ifname}
          IP: {ipaddr}
          GW: {gwaddr}

          <span color='#a6da95'>󰁞 {bandwidthUpBits}</span>	<span color='#ee99a0'>󰁆 {bandwidthDownBits}</span>'';
        on-click-right = "~/.config/hypr/scripts/rofi_network";
        max-length = "10";
      };

      tray = {
        icon-size = 16;
        spacing = 10;
      };

      pulseaudio = {
        # //format =  "{volume}% {icon} {format_source}";
        format = "{icon} {volume}%";
        format-muted = " ";
        format-source = " {volume}%";
        format-source-muted = " ";
        format-icons = {
          headphone = " ";
          hands-free = "󰋐 ";
          headset = "󰋎 ";
          phone = " ";
          portable = " ";
          car = " ";
          default = [ "" " " " " ];
        };
        scroll-step = 5.0;
        # // Commands to execute on events
        on-click = "pulsemixer --toggle-mute";
        on-click-right = "pulsemixer --toggle-mute";
        smooth-scrolling-threshold = 1;
      };

    };

    style = let
      custom = {
        font = "${fontName}";
        font_size = "12px";
        font_weight = "bold";
        text_color = "#cdd6f4";
        secondary_accent = "89b4fa";
        tertiary_accent = "f5f5f5";
        background = "11111B";
        opacity = "0.98";
      };
      # css
    in ''

            /* new catppuccin mocha colors  */
            @define-color rosewater #f5e0dc;
            @define-color flamingo #f2cdcd;
            @define-color pink #f5c2e7;
            @define-color mauve #cba6f7;
            @define-color red #f38ba8;
            @define-color maroon #eba0ac;
            @define-color peach #fab387;
            @define-color yellow #f9e2af;
            @define-color green #a6e3a1;
            @define-color teal #94e2d5;
            @define-color sky #89dceb;
            @define-color sapphire #74c7ec;
            @define-color blue #89b4fa;
            @define-color lavender #b4befe;
            @define-color text #cdd6f4;
            @define-color subtext1 #bac2de;
            @define-color subtext0 #a6adc8;
            @define-color overlay2 #9399b2;
            @define-color overlay1 #7f849c;
            @define-color overlay0 #6c7086;
            @define-color surface2 #585b70;
            @define-color surface1 #45475a;
            @define-color surface0 #313244;
            @define-color base #1e1e2e;
            @define-color mantle #181825;
            @define-color crust #11111b;


            * {
                border: none;
                border-radius: 0px;
                padding: 0;
                margin: 0;
                font-family: ${custom.font};
                font-weight: ${custom.font_weight};
                opacity: ${custom.opacity};
            }

            window#waybar {
                background: none;
            }

            /** ********** Pulseaudio ********** **/
            #pulseaudio {
              color: @yellow;
            }

            #pulseaudio.bluetooth {
              color: @yellow;
            }

            #pulseaudio.muted {
              color: @red;
            }

            /** ********** Network ********** **/
            #network {
              color: @mauve;
            }

            #network.disabled {
              background-color: alpha(@surface0, 0.7);
              color: @subtext0;
            }

            #network.disconnected {
              color: @red;
            }

            #network.linked {}

            #network.ethernet {}

            #network.wifi {}

            /* end network */

            #bluetooth {
              color: @teal;
            }

            #bluetooth.disabled , #bluetooth.off{
              color: @crust;
            }

            #bluetooth.on {}

            #bluetooth.connected {}

            #bluetooth.discoverable {}

            #bluetooth.discovering {}

            #bluetooth.pairable {}

            #backlight {
              color: @yellow;
            }


            /* begin battery */
            #battery {
              color: @green;
            }

            #battery.low {
              color: @red;
            }

            #battery.lower-medium {
              color: @maroon;
            }

            #battery.medium {
              color: @peach;
            }

            #battery.upper-medium {
              color: @yellow;
            }

            #battery.high {
              color: @green;
            }

            #battery {
              color: @green;
            }
            /* end battery */

            #idle_inhibitor {
              color: @green;
            }

            #idle_inhibitor.deactivated {
              color: @red;
            }

            /* begin tray*/

            #tray {
              color: @surface2;
            }

            #tray>.passive {
              -gtk-icon-effect: dim;
            }

            #tray>.needs-attention {
              -gtk-icon-effect: highlight;
            }

            #tray>.active {}

            /* end tray*/

            #workspaces {
              padding: 2px 4px 2px 4px;
            }

            #workspaces button.empty {
                color: @text;
            }
            #workspaces button.active {
                color: @mauve;
            }


            #clock {
                color: @yellow;
            }

            #custom-menu {
              color: @blue;
              padding: 2px 0px 2px 10px;
              font-size: 16px;
            } 
            #custom-power {
            color: @red;
            padding: 2px 10px 2px 10px;
          }

      #backlight,
      #battery,
      #bluetooth,
      #clock,
      #cpu,
      #custom-themes,
      #disk,
      #idle_inhibitor,
      #memory,
      #mode,
      #mpd,
      #network,
      #pulseaudio,
      #tray {
              /* margin: 6px 0px; */
              padding: 2px 6px;
            }
    '';
  };
}
