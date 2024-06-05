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
    ../../programs/zsh.nix
    (import ../../programs/tmux.nix { inherit pkgs; })
  ];

  programs = {
    starship = {
      enable = true;
      enableZshIntegration = true;
    };

  };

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
