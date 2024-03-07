{ config, pkgs, ... }: {
  home.stateVersion = "23.11";
  home.username = "augtheo";
  home.homeDirectory = "/home/augtheo";
  home.sessionVariables = { EDITOR = "nvim"; };

  programs.librewolf = { enable = true; };
  programs.firefox = { enable = true; };

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
  };

  home.packages = with pkgs; [
    cliphist
    emacs
    fzf
    git
    grim
    hyprpaper
    imv
    jq
    kitty
    lf
    libnotify
    mosh
    mpc-cli
    mpv
    ncmpcpp
    neovim
    pistol
    pulsemixer
    rofi-wayland
    slurp
    tmux
    unzip
    waybar
    wl-clipboard
    xdg-utils
    zathura
  ];

  home.file = {
    ".config/hypr".source    = ./hypr;
    ".config/kitty".source   = ./kitty;
    ".config/lf".source      = ./lf;
    ".config/mako".source    = ./mako;
    ".config/rofi".source    = ./rofi;
    ".config/waybar".source  = ./waybar;
    ".config/zathura".source = ./zathura;
  };

  gtk = {
    enable = true;
    theme = {
      name = "Catppuccin-Mocha-Compact-Pink-Dark";
      package = pkgs.catppuccin-gtk.override {
        accents = [ "pink" ];
        size = "compact";
        tweaks = [ "rimless"];
        variant = "mocha";
      };
    };
  };

  services.emacs.enable = true;

  services.mako = { enable = true; };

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

  xdg = {
    enable = true;
    desktopEntries = {
      firefox-private = {
        name = "Firefox Private";
        genericName = "Private Web Browser";
        exec = "firefox %U --private-window";
        terminal = false;
        icon = "firefox";
        categories = [ "Application" "Network" "WebBrowser" ];
        mimeType = [ "text/html" "text/xml" ];
      };
    };
    
    portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-hyprland
      ];
    };

    configFile = {
      "gtk-4.0/assets".source =
        "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/assets";
      "gtk-4.0/gtk.css".source =
        "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/gtk.css";
      "gtk-4.0/gtk-dark.css".source =
        "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/gtk-dark.css";
    };
  };

}
