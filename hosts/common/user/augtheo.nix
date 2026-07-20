{ config, pkgs, ... }: {

  users.mutableUsers = false;

  users.users.augtheo = {
    isNormalUser = true;
    description = "Augustine Theodore";
    extraGroups = [ "networkmanager" "wheel" "docker" "cgit" ];
    shell = pkgs.zsh;
    hashedPasswordFile = config.sops.secrets.augtheo-password.path;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdENALlFJy1vgs6dbnicPDfkbWfEDYb9N75ntiAvVo augtheo@carina"
    ];
  };
}
