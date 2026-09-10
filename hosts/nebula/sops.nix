{ inputs, ... }: {
  imports = [ inputs.sops-nix.nixosModules.sops ];

  sops = {
    defaultSopsFile = ../../secrets/nebula.yaml;
    age.keyFile = "/home/augtheo/.config/sops/age/keys.txt";
  };

  sops.secrets = {
    augtheo-password = {
      neededForUsers = true;
    };
  };
}
