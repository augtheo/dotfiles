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
  rofiClipboard
  rofiMusic
  rofiPowerMenu
  rofiRunner
  rofiScreenshot
  rofiWallpaper
  rofiMpd
]
