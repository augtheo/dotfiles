{ config, pkgs, inputs, ... }:
let userName = "augustine.theodore@cognitedata.com";
in {
  home = {
    stateVersion = "24.11";
    username = "${userName}";
    homeDirectory = "/Users/augustine.theodore@cognitedata.com";
    sessionVariables = { EDITOR = "nvim"; };
  };

  imports = [
    ../../home/programs/kitty.nix
    # ../../home/services/mako.nix
    # ../../home/programs/zathura.nix
    # ../../home/programs/mpv.nix
    # ../../home/programs/ssh.nix
    #
    # ../../home/programs/spicetify.nix
    # ../../home/programs/browsers.nix
    #
    # ../../home/wayland
    # ../../home/shell

  ];

  programs = {
    bat = { enable = true; };

  };

  home.packages = with pkgs; [ mosh neovim ];

}
