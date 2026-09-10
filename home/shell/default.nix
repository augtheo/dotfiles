{ config, pkgs, ... }: {

  imports = [
    ./starship.nix
    ./tmux.nix
    ./zsh.nix
    ./yazi.nix
    ./git.nix
  ];

  home.packages = with pkgs; [

    git
    jq

    lf
    mosh

    #shell utils
    ripgrep
    fd

    # charm / maaslalani
    glow
    slides

  ];

}
