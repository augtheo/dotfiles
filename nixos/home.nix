{ config, pkgs, ... }: {
  home.username = "augtheo";
  home.homeDirectory = "/home/augtheo";
  home.sessionVariables = { EDITOR = "nvim"; };

  programs.librewolf = { enable = true; };
  programs.firefox = {
    enable = true;
  };

  wayland.windowManager.hyprland = {
    enable = true;
    # systemd.enable = true;
  };

  home.packages = with pkgs; [
    cliphist
    fzf
    git
    grim
    hyprpaper
    jq
    kitty
    lf
    libnotify
    mosh
    mpc-cli
    mpv
    ncmpcpp
    neovim
    pulsemixer
    rofi-wayland
    slurp
    tmux
    unzip
    waybar
    wl-clipboard
    zathura
  ];

  home.file.".config/kitty"=  {
    source = ./kitty;
  };

  home.file.".config/waybar" = {
    source = ./waybar;
  };

  home.file.".config/hypr" =  {
    source = ./hypr;
  };

  home.file.".config/rofi" =  {
    source = ./rofi;
  };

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
    extraConfig = ''
      audio_output {
        type "pipewire"
        name "mpd PipeWire output"
      }
    '';
  };

  services.gammastep = {
    enable = true;
    enableVerboseLogging = true;
    dawnTime = "6:00-7:45";
    duskTime = "18:35-20:15";
  };

  home.stateVersion = "23.11";
}
