{
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (import ./options.nix) userName;
in
{
  home = {
    stateVersion = "24.11";
    username = "${userName}";
    homeDirectory = "/home/${userName}";
    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  imports = [
    ../../home/programs/btop.nix
    ../../home/programs/kitty.nix
    ../../home/programs/zathura.nix
    ../../home/programs/mpv.nix
    ../../home/programs/ssh.nix

    ../../home/programs/spicetify.nix
    ../../home/programs/browsers.nix
    ../../home/programs/opencode.nix
    ../../home/programs/agent-skills.nix

    ../../home/wayland
    ../../home/shell

  ];

  programs = {
    bat = {
      enable = true;
    };
    direnv = {
      enable = true;
      enableZshIntegration = true;
    };
    # TODO: include btop in other hosts

  };

  home.packages =
    with pkgs;
    (import ../../home/scripts/rofi.nix { inherit pkgs; })
    ++ [
      (import ../../home/scripts/song-notify.nix { inherit pkgs; })
      # (import ../../home/scripts/album_renderer.nix { inherit pkgs; })
      (import ../../home/scripts/vidthumb.nix { inherit pkgs; })
      (import ../../home/scripts/fmpc.nix { inherit pkgs; })

      # TODO: re-enable when Codeberg is back up
      # inputs.neovim.packages.${pkgs.stdenv.hostPlatform.system}.default
      emacs
      gh
      libnotify
      mosh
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

      # system wide language servers
      nixfmt

      vesktop

      inputs.gwn.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.handy.packages.${pkgs.stdenv.hostPlatform.system}.handy
      wtype
    ];

  home.file = {
    ".config/rofi".source = ../../.config/rofi;
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
  };

  wayland.windowManager.hyprland = {
    configType = "hyprlang";
  };

  gtk = {
    enable = true;
    gtk4.theme = config.gtk.theme;
    theme = {
      name = "Catppuccin-Mocha-Compact-Mauve-Dark";
      package = pkgs.catppuccin-gtk.override {
        accents = [ "mauve" ];
        size = "compact";
        tweaks = [ "rimless" ];
        variant = "mocha";
      };
    };
  };

  services.handy.enable = true;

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
        exec = "${pkgs.firefox}/bin/firefox --private-window %u";
        terminal = false;
        icon = "firefox";
        categories = [
          "Application"
          "Network"
          "WebBrowser"
        ];
        mimeType = [
          "text/html"
          "text/xml"
        ];
      };
    };

    portal = {
      enable = true;
      xdgOpenUsePortal = true;
      config = {
        common.default = [ "gtk" ];
        hyprland.default = [
          "gtk"
          "hyprland"
        ];
      };

      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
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
