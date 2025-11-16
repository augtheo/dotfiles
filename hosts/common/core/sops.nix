{inputs, config} :  {
  imports = [
    inputs.sops-nix.nixosModules.sops
  ];

  sops = {
    defaultSopsFile = ../../../secrets.yaml
  };

  secrets = {
    augtheo-password = {};
    vite-public-key = {};
  }
}
