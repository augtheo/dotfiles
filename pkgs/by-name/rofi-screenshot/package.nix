{
  lib,
  writeShellApplication,
  grim,
  slurp,
  wl-clipboard,
  wf-recorder,
  libnotify,
  imv,
  coreutils,
  gnugrep,
  gnused,
}:
writeShellApplication {
  name = "rofiScreenshot";
  runtimeInputs = [
    grim
    slurp
    wl-clipboard
    wf-recorder
    libnotify
    imv
    coreutils
    gnugrep
    gnused
  ];
  # Keep the scripts' original non-strict shell semantics.
  bashOptions = [ ];
  text = builtins.readFile ./rofi-screenshot.sh;
  meta.platforms = lib.platforms.linux;
}
