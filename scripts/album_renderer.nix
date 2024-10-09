{ pkgs }:
pkgs.writeShellScriptBin "album-renderer" ''
  COVER="/tmp/ncmpcpp/album_cover"

  kitten icat $COVER

  #rerender image when changed
  while ${pkgs.inotify-tools}/bin/inotifywait -q -q -e close_write $COVER; do
    kitten icat $COVER
  done

''
