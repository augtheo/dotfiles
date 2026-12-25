# Linux Wayland desktops (Hyprland).
{
  config,
  lib,
  pkgs,
  theme,
  ...
}:
{
  imports = [
    ./workstation.nix
    ../programs/btop.nix
    ../programs/zathura.nix
    ../programs/mpv.nix
    ../programs/ssh.nix
    ../programs/browsers.nix
    ../programs/xdg.nix
    # TODO: remove rofi (this import, rofi-screenshot/rofi-wallpaper below and in pkgs/by-name, the hyprland binds and layerrule)
    ../programs/rofi.nix
    ../wayland
  ];

  home.packages = with pkgs; [
    rofi-screenshot
    rofi-wallpaper
    song-notify
    vidthumb

    emacs
    libnotify
    mpc
    pistol
    pulsemixer

    ffmpeg
    ffmpegthumbnailer

    zip
    unzip

    xdg-utils

    rclone

    irssi

    doctl
    awscli2
    proton-vpn-cli
    signal-desktop

    nixfmt

    vesktop
  ];

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
  };

  gtk = {
    enable = true;
    gtk4.theme = config.gtk.theme;
    theme = {
      # Must match the directory catppuccin-gtk's build.py writes under share/themes.
      name = "catppuccin-${theme.flavor}-${theme.accent}-compact+rimless";
      package = pkgs.catppuccin-gtk.override {
        accents = [ theme.accent ];
        size = "compact";
        tweaks = [ "rimless" ];
        variant = theme.flavor;
      };
    };
  };

  services = {
    emacs.enable = true;

    mpd = {
      enable = true;
      musicDirectory = "${config.home.homeDirectory}/music";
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
      tray = true;
      enableVerboseLogging = true;
      dawnTime = "6:00-7:45";
      duskTime = "18:35-20:15";
      settings.general.adjustment-method = "wayland";
    };
  };
}
