{ inputs, config, ... }: {
  imports = [ inputs.sops-nix.darwinModules.sops ];

  sops = {
    defaultSopsFile = ../../secrets/cassiopeia.yaml;
    age.keyFile = "/Users/augustine.theodore@cognitedata.com/.config/sops/age/keys.txt";
    secrets = {
      jira-api-token = {
        owner = "augustine.theodore@cognitedata.com";
      };
    };
  };
}
