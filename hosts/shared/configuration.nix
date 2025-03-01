{ config, lib, pkgs, ... }:
let inherit (import ../../system/options.nix) stateVersion;
in {
  security.rtkit.enable = true;
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  networking.hostName = "nebula";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [ "en_US.UTF-8/UTF-8" ];
  };

  users.users.augtheo = {
    isNormalUser = true;
    description = "Augustine Theodore";
    extraGroups = [ "networkmanager" "wheel" "video" "docker" ];
    shell = pkgs.zsh;
    hashedPassword = "$y$j9T$FwL0Xyo1X1anrLh5R6/3N1$XZQnX9aJyVNYbGAYYbQjHMDHvdYl26WVvz3IKp9KYF8";
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      font-awesome
      nerd-fonts.jetbrains-mono
    ];
  };
  programs = {
    light.enable = true;
    dconf.enable = true;
    zsh.enable = true;
    hyprland.enable = true;
  };

  environment.variables = { NIXOS_OZONE_WL = "1"; };

  services = {
    auto-cpufreq.enable = true;

    logind.lidSwitchExternalPower = "ignore";

    flatpak.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # rtorrent = {
    #   enable = true;
    #   dataDir = "~/torrent";
    # };

    udisks2.enable = true;

    xserver = {
      videoDrivers = [ "nvidia" ];
      xkb = {
        layout = "us";
        variant = "";
      };
    };

    greetd = {
      enable = true;
      settings = {
        default_session = {
          command =
            "${pkgs.greetd.tuigreet}/bin/tuigreet --time --cmd Hyprland";
        };
      };
    };

    syncthing = {
      enable = true;
      user = "augtheo";
      dataDir = "/home/augtheo/sync";
    };
  };

  virtualisation.docker.enable = false;

  system.stateVersion = "${stateVersion}";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # nixpkgs.config.allowUnfreePredicate = pkg:
  #   builtins.elem (lib.getName pkg) [
  #     "spotify"
  #     "nvidia-x11"
  #     "nvidia-settings"
  #   ];

  nixpkgs.config.allowUnfree = true;
  # nixpkgs.config.allowUnfreePredicate = pkg:
  #   builtins.elem (lib.getName pkg) [ "spotify" ];
}
