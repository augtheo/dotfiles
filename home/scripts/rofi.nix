{ pkgs }:
let
  rofiWallpaper = pkgs.writeShellScriptBin "rofiWallpaper" ''
    RASI="$HOME/.config/rofi/searcher.rasi"
    WALL_DIR="$HOME/pictures/mountains/"
    CACHE_DIR="/tmp/rofi_wallpaper_thumbnails/"
    ROFI_OVERRIDE="window{width:50%;}element{orientation:vertical;}element-icon{size:300px;}element-text{horizontal-align:0.5;}listview{columns:3;lines:2;}"
    ROFI_COMMAND="rofi -dmenu -theme $RASI -theme-str $ROFI_OVERRIDE"

    # Create cache directory if it doesn't exist
    mkdir -p "$CACHE_DIR"

    # Generate thumbnails
    for IMAGE_PATH in "$WALL_DIR"*.{jpg,jpeg,png,webp}; do
      if [ -f "$IMAGE_PATH" ]; then
        IMAGE_NAME=$(basename "$IMAGE_PATH")
        CACHE_IMAGE_PATH="$CACHE_DIR/$IMAGE_NAME"

        if [ ! -f "$CACHE_IMAGE_PATH" ]; then
          ${pkgs.imagemagick}/bin/convert -strip "$IMAGE_PATH" -thumbnail 500x500^ -gravity center -extent 500x500 "$CACHE_IMAGE_PATH"
        fi
      fi
    done

    # Display Rofi menu and select wallpaper
    WALL_SELECTION=$(find "$WALL_DIR" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) \
      -exec basename {} \; | sort | while read -r A; do echo -en "$A\x00icon\x1f$CACHE_DIR/$A\n"; done | $ROFI_COMMAND)

    [[ -n "$WALL_SELECTION" ]] || exit 1

    # Apply selected wallpaper to all monitors
    SELECTED_BACKGROUND="$WALL_DIR$WALL_SELECTION"
    MONITORS=$(hyprctl monitors | awk '/Monitor/ {print $2}')

    ln -sf "$SELECTED_BACKGROUND" /tmp/wallpaper

    hyprctl hyprpaper unload all
    hyprctl hyprpaper preload "$SELECTED_BACKGROUND"

    for MONITOR in $MONITORS; do
      hyprctl hyprpaper wallpaper "$MONITOR, $SELECTED_BACKGROUND"
    done
  '';

  rofiPowerMenu = pkgs.writeShellScriptBin "rofiPowerMenu" ''

    CONFIG_DIR="$HOME/.config"
    RASI_FILE="$CONFIG_DIR/rofi/picker.rasi"

    PROMPT="$(hostname)"

    declare -A OPTIONS=(
      [" Lock"]="hyprlock"
      [" Logout"]="hyprctl dispatch exit 0"
      [" Suspend"]="mpc -q pause; pulsemixer --mute; hyprlock; systemctl suspend"
      [" Hibernate"]="systemctl hibernate"
      [" Reboot"]="systemctl reboot"
      [" Shutdown"]="systemctl poweroff"
    )

    YES=' YES'
    NO=' NO'

    rofi_cmd() {
      rofi -dmenu \
        -theme-str '#textbox-prompt-colon { str : " "; }' \
        -p "$PROMPT" \
        -markup-rows \
        -theme "$RASI_FILE"
    }

    confirm_cmd() {
      rofi -dmenu \
        -theme-str 'element-text {horizontal-align: 0.5;}' \
        -theme-str 'listview {columns: 2; lines: 1;}' \
        -theme-str 'textbox {horizontal-align: 0.5;}' \
        -p 'Confirmation' \
        -mesg 'Are you sure?' \
        -theme "$RASI_FILE"
    }

    run_rofi() {
      printf "%s\n" "''${!OPTIONS[@]}" | rofi_cmd
    }

    confirm_action() {
      printf "%s\n%s" "$YES" "$NO" | confirm_cmd
    }

    chosen=$(run_rofi)

    if [[ -n "$chosen" && -n "''${OPTIONS[$chosen]}" ]]; then
      confirm=$(confirm_action)
      
      if [[ "$confirm" == "$YES" ]]; then
        eval "''${OPTIONS[$chosen]}"
      fi
    fi
  '';

  rofiRunner = pkgs.writeShellScriptBin "rofiRunner" ''
    DIR="$HOME/.config"
    RASI="$DIR/rofi/searcher.rasi"

    # Run
    rofi \
    	-show drun \
    	-theme-str '#textbox-prompt-colon { str : " "; }' \
    	-theme-str '#entry { placeholder : "Run.. "; }' \
    	-theme "''${RASI}"

  '';

  rofiScreenshot = pkgs.writeShellScriptBin "rofiScreenshot" ''
    CONFIG_DIR="$HOME/.config"
    RASI_FILE="$CONFIG_DIR/rofi/picker.rasi"
    COLORS_FILE="$CONFIG_DIR/rofi/shared/colors.rasi"

    # Extract background and accent colors
    BACKGROUND=$(grep 'background:' "$COLORS_FILE" | cut -d':' -f2 | tr -d ' ' | tr -d ';')
    ACCENT=$(grep 'selected:' "$COLORS_FILE" | cut -d':' -f2 | tr -d ' ' | tr -d ';')

    # Rofi options
    declare -A OPTIONS=(
      ["󰹑 Capture Desktop"]="shotnow"
      ["󰋫 Capture Area"]="shotarea"
      [" Capture Window"]="shotwin"
      ["󰔝 Capture in 3s"]="shot3"
      ["󰔜 Capture in 10s"]="shot10"
      [" Record Screen"]="record"
      ["󰃽 Record Area"]="recordarea"
    )

    # Screenshot directories
    SCREENSHOT_DIR="$HOME/pictures/screenshots"
    RECORDINGS_DIR="$HOME/video/captures"
    mkdir -p "$SCREENSHOT_DIR" "$RECORDINGS_DIR"

    # Rofi command
    rofi_cmd() {
      rofi -dmenu \
        -theme-str '#textbox-prompt-colon { str : " "; }' \
        -p "Screenshot" \
        -markup-rows \
        -theme "$RASI_FILE"
    }

    # Run Rofi with options
    run_rofi() {
      printf "%s\n" "''${!OPTIONS[@]}" | rofi_cmd
    }

    # Notify and view screenshot
    notify_view() {
      NOTIFY_CMD_SHOT="notify-send -h string:x-canonical-private-synchronous:sys-notify-shot -u low "
      ''${NOTIFY_CMD_SHOT} "Copied to clipboard."
      imv "''${SCREENSHOT_DIR}/$FILE"
      ''${NOTIFY_CMD_SHOT} "''${SCREENSHOT_DIR}/$FILE"
      sleep 3
      if [[ -e "''${SCREENSHOT_DIR}/$FILE" ]]; then
        ''${NOTIFY_CMD_SHOT} "Screenshot Saved."
      else
        ''${NOTIFY_CMD_SHOT} "Screenshot Deleted."
      fi
    }

    # Countdown function
    countdown () {
      for SEC in `seq $1 -1 1`; do
        notify-send -h string:x-canonical-private-synchronous:sys-notify-count -t 1000 "Taking shot in : $SEC"
        sleep 1
      done
    }

    # Screenshot functions
    TIME=$(date +%Y-%m-%d-%H-%M-%S)
    FILE="Screenshot_''${TIME}.png"
    VFILE="Capture_''${TIME}.mkv"

    shotnow () {
      countdown '1'
      grim  - | tee "$SCREENSHOT_DIR/$FILE" | wl-copy
      notify_view
    }

    shot3 () {
      countdown '3'
      grim  - | tee "$SCREENSHOT_DIR/$FILE" | wl-copy
      notify_view
    }

    shot10 () {
      countdown '10'
      grim - | tee "$SCREENSHOT_DIR/$FILE" | wl-copy
      notify_view
    }

    shotwin () {
      countdown '1'
      local W_POS=$(hyprctl activewindow | grep 'at:' | cut -d':' -f2 | tr -d ' ' | tail -n1)
      local W_SIZE=$(hyprctl activewindow | grep 'size:' | cut -d':' -f2 | tr -d ' ' | tail -n1 | sed 's/,/x/g')
      grim -g "$W_POS $W_SIZE" - | tee "$SCREENSHOT_DIR/$FILE" | wl-copy
      notify_view
    }

    shotarea () {
      grim -g "$(slurp -b ''${BACKGROUND:1}CC -c ''${ACCENT:1}ff -s ''${ACCENT:1}0D -w 4)" - | tee "$SCREENSHOT_DIR/$FILE" | wl-copy 2> ~/logs.txt
      notify_view
    }

    record() {
      wf-recorder -f "$RECORDINGS_DIR/$VFILE"
    }

    recordarea() {
      wf-recorder -g "$(slurp)" -f "$RECORDINGS_DIR/$VFILE"
    }

    CHOSEN=$(run_rofi)
    if [[ -n "$CHOSEN" && -n "''${OPTIONS[$CHOSEN]}" ]]; then
      ''${OPTIONS[$CHOSEN]}
    fi
  '';

  rofiClipboard = pkgs.writeShellScriptBin "rofiClipboard" ''

    DIR="$HOME/.config"
    RASI="$DIR/rofi/searcher.rasi"

    cliphist list |
    	rofi -dmenu -theme ''${RASI} \
    		-theme-str '#textbox-prompt-colon { str : " "; }' \
    		-theme-str '#entry { placeholder : "Search.. "; }' |
    	cliphist decode | wl-copy

  '';

  rofiBluetooth = pkgs.writeShellScriptBin "rofiBluetooth" ''
        DIR="$HOME/.config"
    RASI="$DIR/rofi/picker.rasi"

    # Constants
    divider="――――――――――――――――――――――――――――――――"
    goback="Back"

    # Checks if bluetooth controller is powered on
    power_on() {
        if bluetoothctl show | grep -q "Powered: yes"; then
            return 0
        else
            return 1
        fi
    }

    # Toggles power state
    toggle_power() {
        if power_on; then
            bluetoothctl power off
            show_menu
        else
            if rfkill list bluetooth | grep -q 'blocked: yes'; then
                rfkill unblock bluetooth && sleep 3
            fi
            bluetoothctl power on
            show_menu
        fi
    }

    # Checks if controller is scanning for new devices
    scan_on() {
        if bluetoothctl show | grep -q "Discovering: yes"; then
            echo "Scan: on"
            return 0
        else
            echo "Scan: off"
            return 1
        fi
    }

    # Toggles scanning state
    toggle_scan() {
        if scan_on; then
            kill $(pgrep -f "bluetoothctl scan on")
            bluetoothctl scan off
            show_menu
        else
            bluetoothctl scan on &
            echo "Scanning..."
            sleep 5
            show_menu
        fi
    }

    # Checks if controller is able to pair to devices
    pairable_on() {
        if bluetoothctl show | grep -q "Pairable: yes"; then
            echo "Pairable: on"
            return 0
        else
            echo "Pairable: off"
            return 1
        fi
    }

    # Toggles pairable state
    toggle_pairable() {
        if pairable_on; then
            bluetoothctl pairable off
            show_menu
        else
            bluetoothctl pairable on
            show_menu
        fi
    }

    # Checks if controller is discoverable by other devices
    discoverable_on() {
        if bluetoothctl show | grep -q "Discoverable: yes"; then
            echo "Discoverable: on"
            return 0
        else
            echo "Discoverable: off"
            return 1
        fi
    }

    # Toggles discoverable state
    toggle_discoverable() {
        if discoverable_on; then
            bluetoothctl discoverable off
            show_menu
        else
            bluetoothctl discoverable on
            show_menu
        fi
    }

    # Checks if a device is connected
    device_connected() {
        device_info=$(bluetoothctl info "$1")
        if echo "$device_info" | grep -q "Connected: yes"; then
            return 0
        else
            return 1
        fi
    }

    # Toggles device connection
    toggle_connection() {
        if device_connected "$1"; then
            bluetoothctl disconnect "$1"
            device_menu "$device"
        else
            bluetoothctl connect "$1"
            device_menu "$device"
        fi
    }

    # Checks if a device is paired
    device_paired() {
        device_info=$(bluetoothctl info "$1")
        if echo "$device_info" | grep -q "Paired: yes"; then
            echo "Paired: yes"
            return 0
        else
            echo "Paired: no"
            return 1
        fi
    }

    # Toggles device paired state
    toggle_paired() {
        if device_paired "$1"; then
            bluetoothctl remove "$1"
            device_menu "$device"
        else
            bluetoothctl pair "$1"
            device_menu "$device"
        fi
    }

    # Checks if a device is trusted
    device_trusted() {
        device_info=$(bluetoothctl info "$1")
        if echo "$device_info" | grep -q "Trusted: yes"; then
            echo "Trusted: yes"
            return 0
        else
            echo "Trusted: no"
            return 1
        fi
    }

    # Toggles device connection
    toggle_trust() {
        if device_trusted "$1"; then
            bluetoothctl untrust "$1"
            device_menu "$device"
        else
            bluetoothctl trust "$1"
            device_menu "$device"
        fi
    }

    # Prints a short string with the current bluetooth status
    # Useful for status bars like polybar, etc.
    print_status() {
        if power_on; then
            printf '󰂯'

            paired_devices_cmd="devices Paired"
            # Check if an outdated version of bluetoothctl is used to preserve backwards compatibility
            if (( $(echo "$(bluetoothctl version | cut -d ' ' -f 2) < 5.65" | bc -l) )); then
                paired_devices_cmd="paired-devices"
            fi

            mapfile -t paired_devices < <(bluetoothctl $paired_devices_cmd | grep Device | cut -d ' ' -f 2)
            counter=0

            for device in "''${paired_devices[@]}"; do
                if device_connected "$device"; then
                    device_alias=$(bluetoothctl info "$device" | grep "Alias" | cut -d ' ' -f 2-)

                    if [ $counter -gt 0 ]; then
                        printf ", %s" "$device_alias"
                    else
                        printf " %s" "$device_alias"
                    fi

                    ((counter++))
                fi
            done
            printf "\n"
        else
            echo "󰂲"
        fi
    }

    # A submenu for a specific device that allows connecting, pairing, and trusting
    device_menu() {
        device=$1

        # Get device name and mac address
        device_name=$(echo "$device" | cut -d ' ' -f 3-)
        mac=$(echo "$device" | cut -d ' ' -f 2)

        # Build options
        if device_connected "$mac"; then
            connected="Connected: yes"
        else
            connected="Connected: no"
        fi
        paired=$(device_paired "$mac")
        trusted=$(device_trusted "$mac")
        options="$connected\n$paired\n$trusted\n$divider\n$goback\nExit"

        # Open rofi menu, read chosen option
        chosen="$(echo -e "$options" | rofi_cmd "$device_name")"

        # Match chosen option to command
        case "$chosen" in
            "" | "$divider")
                echo "No option chosen."
                ;;
            "$connected")
                toggle_connection "$mac"
                ;;
            "$paired")
                toggle_paired "$mac"
                ;;
            "$trusted")
                toggle_trust "$mac"
                ;;
            "$goback")
                show_menu
                ;;
        esac
    }

    # Opens a rofi menu with current bluetooth status and options to connect
    show_menu() {
        # Get menu options
        if power_on; then
            power="Power: on"

            # Human-readable names of devices, one per line
            # If scan is off, will only list paired devices
            devices=$(bluetoothctl devices | grep Device | cut -d ' ' -f 3-)

            # Get controller flags
            scan=$(scan_on)
            pairable=$(pairable_on)
            discoverable=$(discoverable_on)

            # Options passed to rofi
            options="$devices\n$divider\n$power\n$scan\n$pairable\n$discoverable\nExit"
        else
            power="Power: off"
            options="$power\nExit"
        fi

        # Open rofi menu, read chosen option
        chosen="$(echo -e "$options" | rofi_cmd "Bluetooth")"

        # Match chosen option to command
        case "$chosen" in
            "" | "$divider")
                echo "No option chosen."
                ;;
            "$power")
                toggle_power
                ;;
            "$scan")
                toggle_scan
                ;;
            "$discoverable")
                toggle_discoverable
                ;;
            "$pairable")
                toggle_pairable
                ;;
            *)
                device=$(bluetoothctl devices | grep "$chosen")
                # Open a submenu if a device is selected
                if [[ $device ]]; then device_menu "$device"; fi
                ;;
        esac
    }

    rofi_cmd() {
    	rofi -dmenu \
        -theme-str '#textbox-prompt-colon { str : ""; }'  \
    		-mesg "Help" \
    		-theme ''${RASI} \
        -p "$1"
    }

    case "$1" in
        --status)
            print_status
            ;;
        *)
            show_menu
            ;;
    esac

  '';

  rofiMusic = pkgs.writeShellScriptBin "rofiMusic" ''

    DIR="$HOME/.config"
    RASI="$DIR/rofi/searcher.rasi"

    song_position=$(mpc -f "%position%) %artist% - %title%" playlist | \
      rofi -dmenu -i "$1" -theme "$RASI" | \
      sed -n 's/^\([0-9]\+\)).*/\1/p') || return 1
    [ -n "$song_position" ] && mpc -q play $song_position
  '';

  rofiMpd = pkgs.writeShellScriptBin "rofiMpd" ''
        DIR="$HOME/.config"
        theme="$DIR/rofi/picker.rasi"
    status="`mpc status`"
    if [[ -z "$status" ]]; then
    	prompt='Offline'
    	mesg="MPD is Offline"
    else
    	prompt="`mpc -f "%artist%" current`"
    	mesg="`mpc -f "%title%" current` :: `mpc status | grep "#" | awk '{print $3}'`"
    fi

    # Options
    layout=`cat ''${theme} | grep 'USE_ICON' | cut -d'=' -f2`
    if [[ "$layout" == 'NO' ]]; then
      option_0=" Select Song"
    	if [[ ''${status} == *"[playing]"* ]]; then
    		option_1=" Pause"
    	else
    		option_1=" Play"
    	fi
    	option_2="⯀ Stop"
    	option_3=" Previous"
    	option_4=" Next"
    	option_5=" Repeat"
    	option_6=" Random"
    else
      option_0=" "
    	if [[ ''${status} == *"[playing]"* ]]; then
    		option_1=""
    	else         
    		option_1=" "
    	fi
    	option_2=" "
    	option_3=""
    	option_4=""
    	option_5=" "
    	option_6=" "
    fi

    # Toggle Actions
    active=""
    urgent=""
    # Repeat
    if [[ ''${status} == *"repeat: on"* ]]; then
        active="-a 4"
    elif [[ ''${status} == *"repeat: off"* ]]; then
        urgent="-u 4"
    else
        option_5=" Parsing Error"
    fi
    # Random
    if [[ ''${status} == *"random: on"* ]]; then
        [ -n "$active" ] && active+=",5" || active="-a 5"
    elif [[ ''${status} == *"random: off"* ]]; then
        [ -n "$urgent" ] && urgent+=",5" || urgent="-u 5"
    else
        option_6=" Parsing Error"
    fi

    # Rofi CMD
    rofi_cmd() {
    	rofi -theme-str 'textbox-prompt-colon {str: " ";}' \
    		-dmenu \
    		-p "$prompt" \
    		-mesg "$mesg" \
    		''${active} ''${urgent} \
    		-markup-rows \
    		-theme ''${theme}
    }

    # Pass variables to rofi dmenu
    run_rofi() {
    	echo -e "$option_0\n$option_1\n$option_2\n$option_3\n$option_4\n$option_5\n$option_6" | rofi_cmd
    }

    # Execute Command
    run_cmd() {
    	if [[ "$1" == '--opt0' ]]; then
        rofiMusic
    		# mpc -q toggle && notify-send -u low -t 1000 " `mpc current`"
    	elif [[ "$1" == '--opt1' ]]; then
    		mpc -q toggle && notify-send -u low -t 1000 " `mpc current`"
    	elif [[ "$1" == '--opt2' ]]; then
    		mpc -q stop
    	elif [[ "$1" == '--opt3' ]]; then
    		mpc -q prev && notify-send -u low -t 1000 " `mpc current`"
    	elif [[ "$1" == '--opt4' ]]; then
    		mpc -q next && notify-send -u low -t 1000 " `mpc current`"
    	elif [[ "$1" == '--opt5' ]]; then
    		mpc -q repeat
    	elif [[ "$1" == '--opt6' ]]; then
    		mpc -q random
    	fi
    }

    # Actions
    chosen="$(run_rofi)"
    case ''${chosen} in
        $option_0)
    		run_cmd --opt0
            ;;
        $option_1)
    		run_cmd --opt1
            ;;
        $option_2)
    		run_cmd --opt2
            ;;
        $option_3)
    		run_cmd --opt3
            ;;
        $option_4)
    		run_cmd --opt4
            ;;
        $option_5)
    		run_cmd --opt5
            ;;
        $option_6)
    		run_cmd --opt6
            ;;
    esac
  '';

in [
  rofiBluetooth
  rofiClipboard
  rofiMusic
  rofiPowerMenu
  rofiRunner
  rofiScreenshot
  rofiWallpaper
  rofiMpd
]
