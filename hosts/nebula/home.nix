{ config, pkgs, inputs,... }:
let inherit (import ../../system/options.nix) stateVersion userName;
in {
  home = {
    stateVersion = "${stateVersion}";
    username = "${userName}";
    homeDirectory = "/home/${userName}";
    sessionVariables = { EDITOR = "nvim"; };
  };

  imports = [
    inputs.nix-colors.homeManagerModules.default
    ../../programs/btop.nix
    ../../programs/kitty.nix
    ../../services/mako.nix
    ../../programs/starship.nix
    ../../programs/tmux.nix
    ../../programs/zathura.nix
    ../../programs/zsh.nix
    ../../programs/ncmpcpp.nix
    ../../programs/mpv.nix

    ../../programs/spicetify.nix
    ../../programs/browsers.nix

    ../../programs/wayland/waybar.nix
    ../../programs/wayland/hyprland.nix
    ../../programs/wayland/hyprpaper.nix
    ../../programs/wayland/hypridle.nix
    ../../programs/wayland/hyprlock.nix
  ];

  colorscheme= inputs.nix-colors.colorSchemes.gotham;

  programs = {
    bat = { enable = true; };
    # TODO: include btop in other hosts

    thunderbird = {
      enable = true;
      profiles = { "${userName}" = { isDefault = true; }; };
    };

  };

  home.packages = with pkgs;
    (import ../../scripts/rofi.nix { inherit pkgs; }) ++ [
      (import ../../scripts/song-notify.nix { inherit pkgs; })
      (import ../../scripts/album_renderer.nix { inherit pkgs; })
      (import ../../scripts/vidthumb.nix { inherit pkgs; })
      (import ../../scripts/fmpc.nix { inherit pkgs; })

      emacs
      fzf
      git
      jq
      ranger
      libnotify
      mosh
      mpc-cli
      neovim
      pistol
      pulsemixer

      ffmpeg
      ffmpegthumbnailer

      zip
      unzip

      xdg-utils
      # zathura

      #wayland
      cliphist
      grim
      # hypridle
      # hyprlock
      # hyprpaper
      imv
      rofi-wayland
      slurp
      waybar
      wf-recorder
      wl-clipboard

      chromium

      #shell utils
      ripgrep
      fd

      rclone

      irssi

      doctl
      awscli2
      protonvpn-cli_2
      signal-desktop

      # system wide language servers
      nixfmt-classic

      vesktop
    ];

  home.file = {
    # ".config/ncmpcpp".source = ../../.config/ncmpcpp;
    ".config/rofi".source = ../../.config/rofi;
  };

  home.pointerCursor = {
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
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

    # mpd-mpris = {
    #   enable = true;
    #   mpd.useLocal = true; # TODO: configure another mpris instance for remote mpd servers. 
    # };                     # BUG: Figure out why mpd stops
    gammastep = {
      enable = true;
      tray = true;
      enableVerboseLogging = true;
      dawnTime = "6:00-7:45";
      duskTime = "18:35-20:15";
      settings.general.adjustment-method = "wayland";
    };
  };

  xdg = {
    enable = true;
    desktopEntries = {
      firefox-private = {
        name = "Firefox Private";
        genericName = "Private Web Browser";
        exec = "firefox --private-window %u";
        terminal = false;
        icon = "firefox";
        categories = [ "Application" "Network" "WebBrowser" ];
        mimeType = [ "text/html" "text/xml" ];
      };
    };

    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      config = {
        common.default = [ "gtk" ];
        hyprland.default = [ "gtk" "hyprland" ];
      };

      extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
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
