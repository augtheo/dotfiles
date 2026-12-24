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
  printf "%s\n" "${!OPTIONS[@]}" | rofi_cmd
}

# Notify and view screenshot
notify_view() {
  NOTIFY_CMD_SHOT="notify-send -h string:x-canonical-private-synchronous:sys-notify-shot -u low "
  ${NOTIFY_CMD_SHOT} "Copied to clipboard."
  imv "${SCREENSHOT_DIR}/$FILE"
  ${NOTIFY_CMD_SHOT} "${SCREENSHOT_DIR}/$FILE"
  sleep 3
  if [[ -e "${SCREENSHOT_DIR}/$FILE" ]]; then
    ${NOTIFY_CMD_SHOT} "Screenshot Saved."
  else
    ${NOTIFY_CMD_SHOT} "Screenshot Deleted."
  fi
}

# Countdown function
countdown () {
  for SEC in $(seq "$1" -1 1); do
    notify-send -h string:x-canonical-private-synchronous:sys-notify-count -t 1000 "Taking shot in : $SEC"
    sleep 1
  done
}

# Screenshot functions
TIME=$(date +%Y-%m-%d-%H-%M-%S)
FILE="Screenshot_${TIME}.png"
VFILE="Capture_${TIME}.mkv"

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
  local W_POS
  W_POS=$(hyprctl activewindow | grep 'at:' | cut -d':' -f2 | tr -d ' ' | tail -n1)
  local W_SIZE
  W_SIZE=$(hyprctl activewindow | grep 'size:' | cut -d':' -f2 | tr -d ' ' | tail -n1 | sed 's/,/x/g')
  grim -g "$W_POS $W_SIZE" - | tee "$SCREENSHOT_DIR/$FILE" | wl-copy
  notify_view
}

shotarea () {
  grim -g "$(slurp -b "${BACKGROUND:1}CC" -c "${ACCENT:1}ff" -s "${ACCENT:1}0D" -w 4)" - | tee "$SCREENSHOT_DIR/$FILE" | wl-copy 2> ~/logs.txt
  notify_view
}

record() {
  wf-recorder -f "$RECORDINGS_DIR/$VFILE"
}

recordarea() {
  wf-recorder -g "$(slurp)" -f "$RECORDINGS_DIR/$VFILE"
}

CHOSEN=$(run_rofi)
if [[ -n "$CHOSEN" && -n "${OPTIONS[$CHOSEN]}" ]]; then
  ${OPTIONS[$CHOSEN]}
fi

