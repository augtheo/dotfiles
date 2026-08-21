{ pkgs, ... }:
# Fetch the fontName variable from system/options.nix to determine which font to use.
let
  inherit (import ../../system/options.nix) ui;
  fontName = ui.fontName;
in {
  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings.mainBar = {
      position = "top";
      layer = "top";
      height = 5;
      margin-top = 0;
      margin-bottom = 0;
      margin-left = 0;
      margin-right = 0;
      modules-left = [
        # "custom/menu"
        "clock"
        "clock#2"
        "hyprland/workspaces"
        # "mpd"
      ];
      modules-center = [ "mpd" ];
      modules-right = [
        "tray"
        "idle_inhibitor"
        "pulseaudio"
        "pulseaudio#2"
        "pulseaudio#3"
        "pulseaudio#4"
        "backlight"
        "backlight#2"
        # "bluetooth"
        "network"
        "network#2"
        "battery"
        "battery#2"
        "custom/power"
      ];

      backlight = {
        interval = 2;
        format = "{icon}";
        format-icons = [ "󰃞 " "󰃝 " "󰃟 " "󰃠 " ];
        on-scroll-up = "light -A 5%";
        on-scroll-down = "light -U 5%";
        smooth-scrolling-threshold = 1;
        tooltip = false;
      };

      "backlight#2" = {
        interval = 2;
        format = "{percent}%";
        on-scroll-up = "light -A 5%";
        on-scroll-down = "light -U 5%";
        smooth-scrolling-threshold = 1;
      };

      battery = {
        format = "{icon}";
        format-icons = [ " " " " " " " " " " ];
        format-charging = " ";
        format-warning = " ";
        interval = 5;
        states = {
          high = 90;
          upper-medium = 70;
          medium = 50;
          lower-medium = 30;
          low = 10;
        };
        tooltip = false;
      };

      "battery#2" = {
        format = "{capacity}%";
        interval = 5;
        states = {
          high = 90;
          upper-medium = 70;
          medium = 50;
          lower-medium = 30;
          low = 10;
        };
      };

      bluetooth = {
        format = "󰂯";
        format-on = "󰂯";
        format-off = "󰂲";
        format-disabled = "󰂲";
        format-connected = "󰂱 ";
        tooltip = true;
        tooltip-format = ''
          {controller_alias}	{controller_address}

          {num_connections} connected'';
        tooltip-format-connected = ''
          {controller_alias}	{controller_address}

          {num_connections} connected

          {device_enumerate}'';
        tooltip-format-enumerate-connected = "{device_alias}	{device_address}";
        tooltip-format-enumerate-connected-battery =
          "{device_alias}	{device_address}	{device_battery_percentage}%";
        on-click = "vicinae vicinae://extensions/Gelei/bluetooth";
      };
      clock = { format = " "; };

      "clock#2" = {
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
        interval = 60;
      };

      "custom/menu" = {
        format = " ";
        on-click = "rofiRunner";
        tooltip = "false";
      };

      "custom/power" = {
        format = " ";
        tooltip = false;
        on-click = "rofiPowerMenu";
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
          urgent = " ";
          default = " ";
          sort-by-number = true;
        };
      };

      "network" = {
        format-icons = [ "󰤯 " "󰤟 " "󰤢 " "󰤥 " "󰤨 " ];
        interval = 5;
        format-wifi = "{icon}";
        format-disconnected = "󰤫 ";
        format-ethernet = "󰈀 ";
        format-linked = "󰈀 ";
        format-disabled = "󰖪 ";
        tooltip = false;
        on-click = "vicinae vicinae://extensions/dagimg-dot/wifi-commander";
      };

      "network#2" = {
        interval = 5;
        format-wifi = "{essid}";
        format-disconnected = "Disconnected";
        format-disabled = "Disabled";
        format-ethernet = "{ipaddr}/{cidr}";
        format-linked = "{ifname} (No IP)";
        format-alt = " {bandwidthUpBits} |  {bandwidthDownBits}";
        tooltip-format = "Connected to {essid}   {ifname} via {gwaddr}";
        tooltip-format-wifi = ''
          SSID: {essid}({signalStrength}%), {frequency} MHz
          Interface: {ifname}
          IP: {ipaddr}
          GW: {gwaddr}

          <span color='#a6da95'>󰁞 {bandwidthUpBits}</span>	<span color='#ee99a0'>󰁆 {bandwidthDownBits}</span>'';
        on-click = "vicinae vicinae://extensions/dagimg-dot/wifi-commander";
        on-click-right = "kitty -e nmtui";
        max-length = "10";
      };

      tray = {
        icon-size = 16;
        spacing = 10;
      };

      pulseaudio = {
        format = "<span>{icon}</span>";
        format-muted = "󰸈";
        format-icons = {
          headphone = " ";
          hands-free = "󰋐";
          headset = "󰋎";
          phone = "";
          portable = "";
          car = "";
          default = [ "󰕿" "󰖀" "󰕾" ];
        };
        scroll-step = 5.0;
        on-click = "pulsemixer --toggle-mute";
        on-click-right = "kitty -e pulsemixer";
        smooth-scrolling-threshold = 1;
        tooltip = false;
      };

      "pulseaudio#2" = {
        format = "{volume}%";
        format-muted = "";
        scroll-step = 5.0;
        on-click = "pulsemixer --toggle-mute";
        on-click-right = "kitty -e pulsemixer";
        smooth-scrolling-threshold = 1;
      };

      "pulseaudio#3" = {
        format = "{format_source}";
        format-source = "";
        format-source-muted = " ";
        scroll-step = 5.0;
        on-click =
          "pulsemixer --list-sources | grep 'Default' | awk -F'[, ]' ' {print $3}' | xargs -I {} pulsemixer --id  {} --toggle-mute";
        on-click-right = "kitty -e pulsemixer";
        on-scroll-up =
          "pulsemixer --list-sources | grep 'Default' | awk -F'[, ]' ' {print $3}' | xargs -I {} pulsemixer --id  {} --change-volume +5";
        on-scroll-down =
          "pulsemixer --list-sources | grep 'Default' | awk -F'[, ]' ' {print $3}' | xargs -I {} pulsemixer --id  {} --change-volume -5";
        smooth-scrolling-threshold = 1;
        tooltip = false;
      };

      "pulseaudio#4" = {
        format = "{format_source}";
        format-source = "{volume}%";
        format-source-muted = "";
        scroll-step = 5.0;
        on-click =
          "pulsemixer --list-sources | grep 'Default' | awk -F'[, ]' ' {print $3}' | xargs -I {} pulsemixer --id  {} --toggle-mute";
        on-click-right = "kitty -e pulsemixer";
        on-scroll-up =
          "pulsemixer --list-sources | grep 'Default' | awk -F'[, ]' ' {print $3}' | xargs -I {} pulsemixer --id  {} --change-volume +5";
        on-scroll-down =
          "pulsemixer --list-sources | grep 'Default' | awk -F'[, ]' ' {print $3}' | xargs -I {} pulsemixer --id  {} --change-volume -5";
        smooth-scrolling-threshold = 1;
        tooltip-format = "{num_connections} connected";
      };
    };

    style = let
      custom = {
        font = "${fontName}";
        font_size = "16px";
        font_weight = "bold";
        opacity = "0.98";
      };
      # css
    in ''
      /* catppuccin mocha colors  */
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
      	margin: 0px;
      	font-family: "${custom.font}, Font Awesome 6 Free";
      	font-weight: ${custom.font_weight};
      	opacity: ${custom.opacity};
      }

      window#waybar {
        background-color: @mantle;
        color: @text;
        border-bottom: 2px solid @mauve;
        transition-property: background-color;
        transition-duration: .5s;
      }

      /** ********** Pulseaudio ********** **/
      #pulseaudio, #pulseaudio.3{
        background-color: @surface2;
      }

      #pulseaudio, #pulseaudio.2 , #pulseaudio.3, #pulseaudio.4 {
      	color: @yellow;
      }

      /* #pulseaudio.bluetooth { */
      /* 	color: @yellow; */
      /* } */

      #pulseaudio.muted , #pulseaudio.2.muted , #pulseaudio.3.source-muted , #pulseaudio.4.source-muted{
      	color: @red;
      }

      /** ********** Network ********** **/
      #network {
        background-color: @surface2;
      }

      #network, #network.2 {
        color: @mauve;
      }

      #network.disabled, #network.disconnected, #network.2.disabled, #network.2.disconnected{
        color: @red;
      }

      #network.linked {}

      #network.ethernet {}

      #network.wifi {}

      /* end network */

      #bluetooth {
      	color: @teal;
      }

      #bluetooth.disabled,
      #bluetooth.off {
      	color: @red;
      }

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
        background-color: @surface0;
      }

      #idle_inhibitor.deactivated {
      	color: @red;
      }

      /* begin tray*/

      #tray {
      	color: @surface2;
        background-color: @surface0;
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
      	/* padding: 2px 4px 2px 4px; */
      }

      #workspaces button{
        color: @text;
      }
      #workspaces button:hover {
        background-color : @peach;
        color : @crust;
      }

      #workspaces button.active {
      	color: @crust;
        background-color: @green;
      }


      #clock {
      	color: @blue;
      }

      #mpd {
        color: @red;
        background-color: @mantle;
        margin: 6px 0px 6px 0px ;
        padding: 4px 6px;
      }

      #custom-menu {
      	color: @blue;
      	padding: 2px 0px 2px 10px;
      }

      #custom-power {
      	color: @red;
      	padding: 2px 10px 2px 10px;
      }

        #workspaces {
        background-color: @surface0;
        margin: 6px 0px 6px 6px ;
        padding : 0px;
        }

        #backlight, 
        #battery,
        #clock,
        #cpu,
        #disk,
        #memory,
        #pulseaudio,
        #pulseaudio.3,
        #idle_inhibitor,
        #network,
        #tray,
        #bluetooth {
        background-color: @surface0;
        margin: 6px 0px 6px 6px ;
        padding: 4px 6px;
      }

        #backlight.2, 
        #battery.2,
        #clock.2,
        #cpu.2,
        #disk.2,
        #memory.2,
        #pulseaudio.2,
        #pulseaudio.4,
        #network.2,
        #bluetooth.2 {
        background-color: @surface2;
        font-size: 12px;
        font-weight: bold;
        margin: 6px 0px 6px 0px ;
        padding: 5px 6px 4px 6px;
      }

    '';
  };
}
