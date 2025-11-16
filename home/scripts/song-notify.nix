{ pkgs }:
# TODO: Rename to song-change-notifier
pkgs.writeShellScriptBin "song-notify" ''
  COVER="$(
      find "$(dirname "$HOME/music/$(mpc current --format '%file%')" )" \
    -maxdepth 1 \
    -regex ".*\.\(jpg\|gif\|png\|jpeg\)"
  )"

  ALBUM_ART_PATH="$(echo "$COVER" | head -n 1)"
  ALBUM_ART_OUTPUT_DIR="/tmp/ncmpcpp/album_cover"
  ALBUM_ART_OUTPUT_PATH="/tmp/ncmpcpp/album_cover"

  if [ -z "$ALBUM_ART_PATH" ]; then
    AUDIO_FILE="$HOME/music/$(mpc current --format '%file%')"
    ALBUM_ART_PATH="$(dirname "$AUDIO_FILE")/folder.jpg"
    if [ -z "$ALBUM_ART_OUTPUT_DIR"]; then
      mkdir -p "$ALBUM_ART_OUTPUT_DIR"
    fi
    ffmpeg -i "$AUDIO_FILE" -map 0:1 -loglevel quiet "$ALBUM_ART_PATH"
  fi

  notify-send -i "$ALBUM_ART_PATH" "Now Playing" "$(
    mpc --format '%title% \n%artist% - %album%' current
  )"

  cp "$ALBUM_ART_PATH" "$ALBUM_ART_OUTPUT_PATH"
''
