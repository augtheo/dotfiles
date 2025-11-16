{ config, pkgs, ... }: {

  imports = [ ./starship.nix ./tmux.nix ./zsh.nix ./yazi.nix ];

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
