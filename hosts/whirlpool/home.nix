{ config, pkgs, ... }:
let
  inherit (import ../../system/options.nix) stateVersion userName;
in
{
  home = {
    stateVersion = "${stateVersion}";
    username = "augtheo";
    homeDirectory = "/home/augtheo";
    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  imports = [ ../../home/shell ];

  home.packages = with pkgs; [

    fzf
    gh
    git
    jq

    lf
    mosh

    neovim

    #shell utils
    ripgrep
    fd

  ];

}
