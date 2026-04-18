{ config, pkgs, ... }: {

  imports = [ ./starship.nix ./tmux.nix ./zsh.nix ./yazi.nix ./git.nix ];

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

    # charm / maaslalani
    glow
    slides

  ];

}
