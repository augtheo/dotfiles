{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  gwn = inputs.gwn.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  home.packages = [ gwn ];

  programs.tmux.extraConfig = ''
    bind -n M-p display-popup -E -w 80% -h 70% -b rounded -T " workspaces " "${lib.getExe gwn}"
  '';
}
