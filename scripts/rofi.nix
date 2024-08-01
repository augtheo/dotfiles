{pkgs}:
  pkgs.writeShellScriptBin "rofiWallpaper" ''
  RASI="$HOME/.config/rofi/searcher.rasi"
  wall_dir="$HOME/pictures/wallpapers/Wallpapers/images/"
  cache_dir="/tmp/rofi_wallpaper_thumbnails/"
  rofi_override="window{width:50%;}element{orientation:vertical;}element-icon{size:300px;}element-text{horizontal-align:0.5;}listview{columns:3;lines:2;}"
  rofi_command="rofi -dmenu -theme $RASI -theme-str $rofi_override"

  if [ ! -d "$cache_dir" ] ; then
    mkdir -p "$cache_dir"
  fi

  for image_path in "$wall_dir"*.{jpg,jpeg,png,webp}; do
    if [ -f "$image_path" ]; then
      image=$(basename "$image_path")
      
        if [ ! -f "$cache_dir/$image" ] ; then
          ${pkgs.imagemagick}/bin/convert -strip "$image_path" -thumbnail 500x500^ -gravity center -extent 500x500 "$cache_dir$image" &> "$HOME/logs.txt"
        fi
    fi
  done

  wall_selection=$(find "$wall_dir"  -maxdepth 1  -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \) -exec basename {} \; | sort | while read -r A ; do  echo -en "$A\x00icon\x1f""$cache_dir"/"$A\n" ; done | $rofi_command)

  [[ -n "$wall_selection" ]] || exit 1

  monitors=$(hyprctl monitors | grep Monitor | awk '{print $2}')
  selected_background="$wall_dir$wall_selection"
  hyprctl hyprpaper unload all
  hyprctl hyprpaper preload "$selected_background"
  for monitor in $monitors;do 
    hyprctl hyprpaper wallpaper "$monitor, $selected_background"
  done;
  ''
