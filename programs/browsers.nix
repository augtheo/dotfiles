{ config, lib, pkgs, inputs, ... }:
let
  textfox = pkgs.fetchFromGitHub {
    owner = "adriankarlen";
    repo = "textfox";
    rev = "6e266fb294692df41f69bf28d94a0acc61e75abb";
    hash = "sha256-cfCyNiNRjMEdzdLohScF8dwMcHaysmKu+p+TT/sL31Q=";
  };
  photon = pkgs.fetchFromGitHub {
    owner = "black7375";
    repo = "Firefox-UI-Fix";
    rev = "f3dc0d3ad4fd0e2ca4d5bbe5df894a3e2030a7a1";
    hash = "sha256-rKsDpK00UL/R/ld2aKj3sKzi/3UESxlTWBY/hyVhHxk=";
  };
in {

  # imports = [ inputs.textfox.homeManagerModules.default ];
  #
  # textfox = {
  #   enable = true;
  #   profile = "experiment";
  # };

  programs.librewolf = {
    enable = true;
  };

  programs.firefox = {
    enable = true;
    profiles = {
      augtheo = {
        id = 0;
        extraConfig = builtins.readFile "${textfox}/user.js";
      };
      v2 = {
        id = 1;
        extraConfig = builtins.readFile "${photon}/user.js";
      };
    };

  };

  home.file.".mozilla/firefox/${config.programs.firefox.profiles.augtheo.path}/chrome".source =
    "${textfox}/chrome";
  home.file.".mozilla/firefox/${config.programs.firefox.profiles.v2.path}/chrome".source =
    "${photon}";
}
