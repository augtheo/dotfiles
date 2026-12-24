{ inputs, user, ... }:
{
  imports = [ inputs.sops-nix.darwinModules.sops ];

  sops = {
    defaultSopsFile = ../../secrets/cassiopeia.yaml;
    age.keyFile = "${user.home}/.config/sops/age/keys.txt";
    secrets.jira-api-token.owner = user.name;
  };
}
