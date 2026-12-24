{
  lib,
  writeShellApplication,
  imagemagick,
  findutils,
  coreutils,
  gawk,
}:
writeShellApplication {
  name = "rofiWallpaper";
  runtimeInputs = [
    imagemagick
    findutils
    coreutils
    gawk
  ];
  # Keep the scripts' original non-strict shell semantics.
  bashOptions = [ ];
  text = builtins.readFile ./rofi-wallpaper.sh;
  meta.platforms = lib.platforms.linux;
}
