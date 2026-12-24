{
  config,
  inputs,
  lib,
  pkgs,
  user,
  ...
}:
{
  imports = [
    inputs.disko.nixosModules.default
    ./disk-config.nix
    ./hardware-configuration.nix
    ./sops.nix

    ../../modules/nixos/desktop.nix
    ../../modules/nixos/gaming.nix
  ];

  users.users.${user.name}.hashedPasswordFile = config.sops.secrets.augtheo-password.path;

  services.greetd = {
    enable = true;
    settings = {
      default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'uwsm start hyprland.desktop'";
    };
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
}
