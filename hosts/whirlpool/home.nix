{ config, pkgs, ... }: {
  home = {
    stateVersion = "23.11";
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
