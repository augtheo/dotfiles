# Machines I sit in front of (Linux desktops and the Mac).
{ inputs, pkgs, ... }:
{
  imports = [
    ./base.nix
    ../programs/kitty.nix
    ../programs/spicetify.nix
    ../programs/opencode.nix
    ../programs/agent-skills.nix
  ];

  home.packages = [
    inputs.gwn.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
