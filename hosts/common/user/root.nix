{
  config,
  pkgs,
  inputs,
  ...
}:
{

  imports = [ inputs.sops-nix.nixosModules.sops ];
  # sops

  # sops.defaultSopsFile = ../../../secrets.yaml;
  # sops.secrets.augtheo-password.neededForUsers = true;
  # users.mutableUsers = false;

  users.users.root = {
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdENALlFJy1wvgs6dbnicPDfkbWfEDYb9N75ntiAvVo augtheo@carina"
    ];
  };
}
