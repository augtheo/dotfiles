{ inputs, pkgs, ... }:
{
  imports = [
    ../../home/profiles/desktop.nix
    inputs.handy.homeManagerModules.default
  ];

  home.packages = [
    inputs.handy.packages.${pkgs.stdenv.hostPlatform.system}.handy
    pkgs.wtype
  ];

  services.handy.enable = true;
}
