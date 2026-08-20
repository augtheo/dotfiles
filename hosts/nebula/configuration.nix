{ config, inputs, lib, pkgs, ... }:

{
  imports = [
    inputs.disko.nixosModules.default
    ./disk-config.nix
    ./hardware-configuration.nix

    inputs.home-manager.nixosModules.home-manager
    ./home-manager.nix

    ./sops.nix

    #users
    ../common/user/augtheo.nix
  ];

  users.users.augtheo.hashedPasswordFile = config.sops.secrets.augtheo-password.path;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  networking.hostName = "nebula";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [ font-awesome nerd-fonts.jetbrains-mono ];
  };
  services.displayManager.dms-greeter = {
    enable = true;
    compositor.name = "hyprland";
  };
  programs.hyprland.enable = true;
  programs.dms-shell = {
    enable = true;

    systemd = {
      enable = true;
      restartIfChanged = true;
    };

    enableSystemMonitoring = true;
    enableClipboard = true;
    enableVPN = true;
    enableDynamicTheming = true;
    enableAudioWavelength = true;
    enableCalendarEvents = true;
  };

  programs.uwsm = {
    enable = true;
  };

  programs = {
    hyprland.withUWSM = true;
    zsh.enable = true;
    light.enable = true;
    dconf.enable = true;
  };

  environment.variables = { NIXOS_OZONE_WL = "1"; };

  services = {
    logind.settings.Login.HandleLidSwitchExternalPower = "ignore";

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    udisks2.enable = true;

    syncthing = {
      enable = true;
      user = "augtheo";
      dataDir = "/home/augtheo/sync";
    };
  };

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  hardware.graphics = {
    enable = true;
  };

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

  system.stateVersion = "24.11";

  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs.steam.gamescopeSession.enable = true;

  environment.systemPackages = with pkgs; [ mangohud ];
  environment.pathsToLink =
    [ "/share/applications" "/share/xdg-desktop-portal" ];

  # TODO: remove redundant allowUnfreePredicate (already handled by flake.nix mkPkgs)
  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "spotify"
    ];
}
