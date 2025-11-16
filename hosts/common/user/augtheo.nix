{config, pkgs, inputs, ...} : {

  imports = [
    inputs.sops-nix.nixosModules.sops
  ];
  # sops

  # sops.defaultSopsFile = ../../../secrets.yaml;
  # sops.secrets.augtheo-password.neededForUsers = true;
  # users.mutableUsers = false;

  users.users.augtheo = {
    isNormalUser = true;
    description = "Augustine Theodore";
    extraGroups = [ "networkmanager" "wheel" "docker" "cgit" ];
    shell = pkgs.zsh;
    hashedPassword =
      "$y$j9T$.xpQg1sfsk9zAoHowrL1J1$lsDANU.evFcak5BBSYQ0hPD6vIbXAK.cM2zqghzy9p2";
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdENALlFJy1wvgs6dbnicPDfkbWfEDYb9N75ntiAvVo augtheo@carina"
    ];
  };
}
