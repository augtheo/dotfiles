{
  inputs,
  lib,
  pkgs,
  theme,
  user,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.default
    ./disk-config.nix
    ./hardware-configuration.nix
    # ./sops.nix

    ../../modules/nixos/desktop.nix
    ../../modules/nixos/gaming.nix
  ];

  # Pretty boot: plymouth splash (also renders the LUKS unlock prompt)
  boot.initrd.systemd.enable = true;
  boot.kernelParams = [
    "quiet"
    "nvidia-drm.modeset=1"
  ];
  boot.plymouth.enable = true;

  users.users.${user.name}.password = "changeme";

  services = {
    tlp = {
      enable = true;
      pd.enable = true;
    };
    thermald.enable = true;

    displayManager.sddm = {
      enable = true;
      wayland.enable = true;
      settings = {
        General.HwCursor = "true";
        Theme.CursorTheme = "catppuccin-${theme.flavor}-dark-cursors";
        Theme.CursorThemeSize = 24;
      };
    };
  };

  catppuccin = {
    plymouth.enable = true;
    cursors = {
      enable = true;
      accent = "dark";
    };
    sddm = {
      enable = true;
      font = theme.fontName;
      fontSize = "11";
      background = ../../wallpapers/desktop.jpg;
    };
  };

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    powerManagement = {
      enable = true;
      finegrained = true;
    };
    primeBatterySaverSpecialisation = true;
  };

  specialisation = {
    gaming-time.configuration = {
      hardware.nvidia.prime = {
        sync.enable = lib.mkForce false;
        offload = {
          enable = lib.mkForce true;
          enableOffloadCmd = lib.mkForce true;
        };
      };
    };
  };

  system.stateVersion = "24.11";

  environment.systemPackages = with pkgs; [
    # client for the vicinae power-profile extension; talks to tlp-pd, daemon stays TLP-only
    power-profiles-daemon
  ];
  environment.pathsToLink = [ "/share/icons" ];
}
