{ config, pkgs, ... }:
let inherit (import ../../system/options.nix) stateVersion userName;
in {
  home = {
    stateVersion = "${stateVersion}";
    username = "augtheo";
    homeDirectory = "/home/augtheo";
    sessionVariables = { EDITOR = "nvim"; };
  };

  imports = [
    ../../programs/starship.nix
    ../../programs/tmux.nix
    ../../programs/zsh.nix
  ];

  home.packages = with pkgs; [

    fzf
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
