{
  pkgs,
  user,
  theme,
  ...
}:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.graphics.enable = true;

  networking.networkmanager.enable = true;

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      font-awesome
      (theme.fontPackage pkgs)
    ];
  };

  programs = {
    hyprland = {
      enable = true;
      withUWSM = true;
    };
    uwsm.enable = true;
    dconf.enable = true;
  };

  environment.variables.NIXOS_OZONE_WL = "1";
  environment.systemPackages = [ pkgs.brightnessctl ];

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
      user = user.name;
      dataDir = "${user.home}/sync";
    };
  };

  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ];
}
