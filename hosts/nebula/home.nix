{ config, pkgs, ... }:
let inherit (import ../../system/options.nix) stateVersion userName;
in {
  home = {
    stateVersion = "${stateVersion}";
    username = "${userName}";
    homeDirectory = "/home/${userName}";
    sessionVariables = { EDITOR = "nvim"; };
  };

  imports = [
    ../../programs/zsh.nix
    (import ../../programs/tmux.nix { inherit pkgs; })
  ];

  programs = {
    firefox = { enable = true; };
    # TODO: include btop in other hosts
    btop = {
      enable = true;
      settings = {
        color_theme = "TTY";
        theme_background = false;
        rounded_corners = false;
        vim_keys = true;
      };
    };

    starship = {
      enable = true;
      enableZshIntegration = true;
    };

    thunderbird = {
      enable = true;
      profiles = { "${userName}" = { isDefault = true; }; };
    };

  };

  wayland.windowManager.hyprland = {
    enable = true;
  };

  home.packages = with pkgs; [
    (import ../../scripts/song-notify.nix { inherit pkgs; })
    (import ../../scripts/vidthumb.nix { inherit pkgs; })
    (import ../../scripts/fmpc.nix { inherit pkgs; })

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
    (ncmpcpp.override { visualizerSupport = true; })
    chromium
    neovim
    pistol
    pulsemixer

    ffmpeg
    ffmpegthumbnailer

    zip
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

    irssi

    doctl
    awscli2
    protonvpn-cli
    signal-desktop

  ];

  home.file = {
    ".config/hypr".source = ../../.config/hypr;
    ".config/kitty".source = ../../.config/kitty;
    ".config/lf".source = ../../.config/lf;
    ".config/mako".source = ../../.config/mako;
    ".config/ncmpcpp".source = ../../.config/ncmpcpp;
    ".config/rofi".source = ../../.config/rofi;
    ".config/waybar".source = ../../.config/waybar;
    ".config/zathura".source = ../../.config/zathura;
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

  services = {

    emacs.enable = true;

    mako = { enable = true; };

    mpd = {
      enable = true;
      musicDirectory = "/home/${userName}/music";
      extraConfig = ''

        audio_output {
          type "pipewire"
          name "mpd_pipewire"
        }

        # Enable generation of FFT data
        audio_output {
            type                "fifo"
            name                "mpd_fifo"
            path                "/tmp/mpd.fifo"
            format              "44100:16:2"
        }
      '';
    };

    gammastep = {
      enable = true;
      enableVerboseLogging = true;
      dawnTime = "6:00-7:45";
      duskTime = "18:35-20:15";
    };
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

    # portal = {
    #   enable = true;
    #   configPackages = [ pkgs.xdg-desktop-portal-hyprland ];
    # };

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
