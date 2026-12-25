{ inputs, pkgs, ... }:
{
  imports = [
    ../../home/profiles/workstation.nix
    ../../home/programs/lazygit.nix
    ../../home/programs/gh-dash.nix
    ../../home/programs/posting.nix
    ../../home/programs/k9s.nix
    ../../home/programs/hex.nix
    ../../home/programs/browsers/firefox.nix
    ../../home/programs/claude-code.nix
  ];

  targets.darwin = {
    copyApps.enable = true;
    linkApps.enable = false;
  };

  home.packages = with pkgs; [
    lazydocker
    colima
    docker

    (google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.gke-gcloud-auth-plugin ])
    awscli2
    azure-cli

    kubelogin

    opcua-commander

    harlequin

    inputs.macshot-flake.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.hunk-gh-import-review.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
