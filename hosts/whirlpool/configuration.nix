{ config, pkgs, ... }:

{
  imports = [ "${pkgs}/nixos/modules/virtualisation/digital-ocean-image.nix" ];

  virtualisation.digitalOceanImage.compressionMethod = "bzip2";

  networking.hostName = "whirlpool";
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 80 443 ];

  time.timeZone = "Asia/Kolkata";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [ "en_US.UTF-8/UTF-8" ];
  };

  users.users.augtheo = {
    isNormalUser = true;
    description = "Augustine Theodore";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDrL/eBue2PzRz1mEv9DhWi7pwx+u7tfoF7JZPJm7bAmHxRF8riy5UQD5Sr2j1II45a6ctd/5DuEim1SOa2xxE0ZBaflkZoJtonQSUY0C2QE9F0gdWtpkKqwhdCaWVM00y+7AJmnc6m7WbUbMBlFbqiyssnAPYO9D8+ljDq5XZcuuu89hGf2K5yn70R3kd2pe8qs7oOLFeCDyY+bHmNPVsHruvgKIP6nAXb0H1gFAh0jY14k34mnms/A/KCG2msgdxJ+2uTxtSTRtwewF43AC6K+mrD/8+A13c1CzeS1Xrhv5+COsDw3wy9Sw9ZaEdndK238ZZNLQg18ksK2Y9xk7Ul augustine.theodore@nebula"
    ];
  };

  programs = {
    zsh.enable = true;
    mosh.enable = true;
  };

  virtualisation.docker.enable = true;

  system.stateVersion = "23.11";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

}
