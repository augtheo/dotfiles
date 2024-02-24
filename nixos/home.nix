{ config, pkgs, ... }: {
  home.username = "augtheo";
  home.homeDirectory = "/home/augtheo";
  home.sessionVariables = { EDITOR = "nvim"; };

  programs.librewolf = { enable = true; };
  home.packages = with pkgs; [
    cliphist
    fzf
    git
    grim
    hyprpaper
    jq
    kitty
    libnotify
    mpv
    neovim
    pulsemixer
    rofi-wayland
    slurp
    tmux
    waybar
    wl-clipboard
  ];

  services.mako = {
    enable = true;
    extraConfig = ''
      background-color=#1e1e2e
      text-color=#cdd6f4
      border-color=#89b4fa
      progress-color=over #313244

      [urgency=high]
      border-color=#fab387
    '';
  };

  services.mpd = {
    enable = true;
    musicDirectory = "/home/augtheo/music";
  };

  services.gammastep = {
    enable = true;
    enableVerboseLogging = true;
    dawnTime = "6:00-7:45";
    duskTime = "18:35-20:15";
  };

  home.stateVersion = "23.11";
}
