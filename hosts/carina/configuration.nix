{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  theme = (import ./../../themes/mocha.nix) { };
in
{
  imports = [
    inputs.disko.nixosModules.default
    ./disk-config.nix
    ./hardware-configuration.nix

    # home configuration
    inputs.home-manager.nixosModules.home-manager
    ./home-manager.nix

    # sops
    # ./sops.nix

    #users
    ../common/user/augtheo.nix
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Pretty boot: plymouth splash (also renders the LUKS unlock prompt)
  boot.initrd.systemd.enable = true;
  boot.kernelParams = [ "quiet" ];
  boot.plymouth = {
    enable = true;
    theme = "catppuccin-mocha";
    themePackages = [ (pkgs.catppuccin-plymouth.override { variant = "mocha"; }) ];
  };

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  users.users.augtheo.password = "changeme";

  networking.hostName = "carina"; # Define your hostname.
  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager.enable = true; # Easiest to use and most distros use this by default.

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      font-awesome
      nerd-fonts.jetbrains-mono
    ];
  };
  programs.hyprland.enable = true;

  programs.uwsm = {
    enable = true;
    # You must configure the waylandCompositors suboptions so that UWSM knows which compositors to manage.
    # waylandCompositors = {
    #   hyprland = {
    #     prettyName = "Hyprland";
    #     comment = "Hyprland compositor managed by UWSM";
    #     binPath = "${pkgs.hyprland}/bin/Hyprland";
    #   };
    # };
  };

  programs = {
    hyprland.withUWSM = true;
    zsh.enable = true;
    dconf.enable = true;
  };

  environment.variables = {
    NIXOS_OZONE_WL = "1";
  };

  services = {
    #auto-cpufreq.enable = true;
    logind.settings.Login.HandleLidSwitchExternalPower = "ignore";
    # logind.lidSwitchExternalPower = "ignore";

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    udisks2.enable = true;

    # xserver = {
    #   videoDrivers = [ "nvidia" ];
    #   xkb = {
    #     layout = "us";
    #     variant = "";
    #   };
    # };

    displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      # Catppuccin Mocha to match plymouth / hyprland (mauve accent).
      theme = "catppuccin-mocha-mauve";
    };

    syncthing = {
      enable = true;
      user = "augtheo";
      dataDir = "/home/augtheo/sync";
    };
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  #gaming
  hardware.graphics = {
    enable = true;
    # enable32Bit = true;
  };
  # hardware.nvidia.open = true;
  # hardware.nvidia.prime = {
  #   offload = {
  #     enable = true;
  #     enableOffloadCmd = true;
  #   };
  #
  #   # integrated
  #   intelBusId = "PCI:0:0:0";
  #   # amdgpuBusId = "PCI:6:0:0"
  #
  #   # dedicated
  #   nvidiaBusId = "PCI:1:0:0";
  # };

  specialisation = {
    gaming-time.configuration = {

      hardware.nvidia = {
        prime.sync.enable = lib.mkForce true;
        prime.offload = {
          enable = lib.mkForce false;
          enableOffloadCmd = lib.mkForce false;
        };
      };

    };
  };

  # hardware.opengl has beed changed to hardware.graphics

  # services.xserver.videoDrivers = [ "nvidia" ];
  # services.xserver.videoDrivers = ["amdgpu"];

  # hardware.nvidia.modesetting.enable = true;

  system.stateVersion = "24.11";

  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs.steam.gamescopeSession.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    brightnessctl
    (catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
      font = theme.fontName;
      fontSize = "11";
    })
  ];
  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ];
}
