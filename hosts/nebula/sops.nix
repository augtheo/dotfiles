{
  imports = [ ../../modules/nixos/sops.nix ];

  sops.secrets.augtheo-password.neededForUsers = true;
}
