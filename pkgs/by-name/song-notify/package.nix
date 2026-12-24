{
  lib,
  writeShellApplication,
  mpc,
  ffmpeg,
  libnotify,
  findutils,
  coreutils,
}:
writeShellApplication {
  name = "song-notify";
  runtimeInputs = [
    mpc
    ffmpeg
    libnotify
    findutils
    coreutils
  ];
  # Keep the scripts' original non-strict shell semantics.
  bashOptions = [ ];
  text = builtins.readFile ./song-notify.sh;
}
