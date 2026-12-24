{
  lib,
  writeShellApplication,
  mpc,
  fzf,
  gnused,
}:
writeShellApplication {
  name = "fmpc";
  runtimeInputs = [
    mpc
    fzf
    gnused
  ];
  # Keep the scripts' original non-strict shell semantics.
  bashOptions = [ ];
  text = builtins.readFile ./fmpc.sh;
}
