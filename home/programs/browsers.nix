{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{

  imports = [ ./browsers/firefox.nix ];
  programs.librewolf = {
    enable = true;
  };
  home.packages = with pkgs; [
    chromium
    google-chrome
  ];

}
