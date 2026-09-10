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

in
[
  rofiScreenshot
  rofiWallpaper
]
