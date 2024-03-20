{ pkgs }:
pkgs.writeShellScriptBin "song-notify" ''
  find "$(dirname "/home/augtheo/music/$(mpc current --format '%file%')")" -maxdepth 1 -regex ".*\.\(jpg\|gif\|png\|jpeg\)" | head -n 1 | xargs -I {} notify-send -i {} "Now Playing" "$(mpc --format '%title% \n%artist% - %album%' current)"
''
