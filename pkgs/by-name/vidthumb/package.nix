{
  lib,
  writeShellApplication,
  jq,
  ffmpegthumbnailer,
  util-linux,
  coreutils,
}:
writeShellApplication {
  name = "vidthumb";
  runtimeInputs = [
    jq
    ffmpegthumbnailer
    util-linux
    coreutils
  ];
  # Keep the scripts' original non-strict shell semantics.
  bashOptions = [ ];
  text = builtins.readFile ./vidthumb.sh;
}
