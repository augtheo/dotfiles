# Per-host secrets at secrets/<hostname>.yaml, decrypted with the user's age key.
{
  config,
  inputs,
  user,
  ...
}:
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  sops = {
    defaultSopsFile = ../../secrets/${config.networking.hostName}.yaml;
    age.keyFile = "${user.home}/.config/sops/age/keys.txt";
  };
}
