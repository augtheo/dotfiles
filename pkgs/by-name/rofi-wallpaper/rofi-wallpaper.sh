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
      convert -strip "$IMAGE_PATH" -thumbnail 500x500^ -gravity center -extent 500x500 "$CACHE_IMAGE_PATH"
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

