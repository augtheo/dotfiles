{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;

  # Upstream's flake only packages Linux; on the Mac install the release app.
  hexDarwin = pkgs.stdenvNoCC.mkDerivation rec {
    pname = "hex";
    version = "3.9.1";
    src = pkgs.fetchurl {
      url = "https://github.com/anomalyco/hex/releases/download/v${version}/hex-${version}-macos-arm64.zip";
      hash = "sha256-X/EhwUOHENhYMJBMzwxxALYHrL3KBychZuYjX/JQ4nc=";
    };
    nativeBuildInputs = [ pkgs.unzip ];
    sourceRoot = ".";
    dontFixup = true;
    installPhase = ''
      mkdir -p $out/Applications
      cp -R Hex.app $out/Applications/
    '';
    meta.platforms = lib.platforms.darwin;
  };
in
{
  imports = [ inputs.hex.homeManagerModules.hex ];

  programs.hex = lib.mkIf isLinux {
    enable = true;
    autostart = true;
  };

  home.packages = lib.optional isDarwin hexDarwin;
}
