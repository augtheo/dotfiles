{ pkgs, ... }:
# TODO: on carina (Linux), use the upstream flake (github:anomalyco/hex) via
# homeManagerModules.hex instead of this darwin-only release package.
let
  hex = pkgs.stdenvNoCC.mkDerivation rec {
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
    meta.platforms = pkgs.lib.platforms.darwin;
  };
in
{
  home.packages = [ hex ];
}
