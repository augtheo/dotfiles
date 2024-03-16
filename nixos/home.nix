{ config, pkgs, ... }: {
  home.stateVersion = "23.11";
  home.username = "augtheo";
  home.homeDirectory = "/home/augtheo";
  home.sessionVariables = { EDITOR = "nvim"; };

  programs.librewolf = { enable = true; };
  programs.firefox = { enable = true; };
  programs.bash = {
    enable = true;
    enableCompletion = true;
    initExtra = ''
      # FZF
      if command -v fzf-share >/dev/null; then
        source "$(fzf-share)/key-bindings.bash"
        source "$(fzf-share)/completion.bash"
      fi


      export FZF_DEFAULT_OPTS=" \
      --info=inline --border=sharp --margin=1 \
      --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
      --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
      --color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
      --preview-window=border-sharp"
    '';
  };

  programs.tmux = {
    enable = true;
    extraConfig = ''
      set -g status-position top
    '';
    terminal = "tmux-256color";
    plugins = with pkgs; [ {
      plugin = tmuxPlugins.catppuccin;
      extraConfig = ''
      set -g @catppuccin_window_right_separator "█ "
      set -g @catppuccin_window_number_position "right"
      set -g @catppuccin_window_middle_separator " █"

      set -g @catppuccin_window_default_fill "number"
      set -g @catppuccin_window_current_fill "number"

      set -g @catppuccin_status_modules_right "application session user host date_time"
      set -g @catppuccin_status_fill "all"
      set -g @catppuccin_status_left_separator " "
      set -g @catppuccin_status_right_separator " "

      set -g @catppuccin_date_time_icon "null"
      set -g @catppuccin_application_icon "null"
      set -g @catppuccin_user_icon "null"
      set -g @catppuccin_session_icon "null"
      set -g @catppuccin_date_time_text "%Y-%m-%d %H:%M"
      '';
      }
    ];
  };

  programs.thunderbird = {
    enable = true;
    profiles = { augtheo = { isDefault = true; }; };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
  };

  home.packages = with pkgs; [
    (import ./utils/song-notify.nix {inherit pkgs;})

    emacs
    fzf
    git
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
    # tmux
    unzip
    xdg-utils
    zathura

    #wayland
    cliphist
    grim
    hypridle
    hyprlock
    hyprpaper
    imv
    rofi-wayland
    slurp
    waybar
    wf-recorder
    wl-clipboard

    #shell utils
    ripgrep
    fd
  ];

  home.file = {
    ".config/hypr".source = ./hypr;
    ".config/kitty".source = ./kitty;
    ".config/lf".source = ./lf;
    ".config/mako".source = ./mako;
    ".config/ncmpcpp".source = ./ncmpcpp;
    ".config/rofi".source = ./rofi;
    ".config/waybar".source = ./waybar;
    ".config/zathura".source = ./zathura;
  };

  gtk = {
    enable = true;
    theme = {
      name = "Catppuccin-Mocha-Compact-Pink-Dark";
      package = pkgs.catppuccin-gtk.override {
        accents = [ "pink" ];
        size = "compact";
        tweaks = [ "rimless" ];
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
      extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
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
