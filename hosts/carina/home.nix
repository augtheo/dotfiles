{ pkgs, ... }:
{
  imports = [
    ../../home/profiles/desktop.nix
  ];

  home.packages = [
    pkgs.wtype
  ];
}
