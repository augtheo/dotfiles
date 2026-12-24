{
  config,
  pkgs,
  inputs,
  ...
}:
let
  userName = "augustine.theodore@cognitedata.com";
in
{
  home = {
    stateVersion = "24.11";
    username = "${userName}";
    homeDirectory = "/Users/augustine.theodore@cognitedata.com";
    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  imports = [
    # "${inputs.cognite-infra}/tools/nk/nk.nix"
    ../../home/programs/kitty.nix
    ../../home/programs/lazygit.nix
    ../../home/programs/gh-dash.nix
    ../../home/programs/posting.nix
    ../../home/programs/k9s.nix
    ../../home/programs/hex.nix
    # ../../home/services/mako.nix
    # ../../home/programs/zathura.nix
    # ../../home/programs/mpv.nix
    # ../../home/programs/ssh.nix
    #
    ../../home/programs/spicetify.nix
    ../../home/programs/browsers/firefox.nix
    ../../home/programs/opencode.nix
    ../../home/programs/claude-code.nix
    ../../home/programs/agent-skills.nix
    #
    # ../../home/wayland
    ../../home/shell
    # ./envoluntary.nix
  ];

  programs = {
    bat = {
      enable = true;
    };
    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

  };

  home.packages = with pkgs; [
    inputs.neovim.packages.${pkgs.stdenv.hostPlatform.system}.default
    mosh
    lazydocker
    colima
    docker
    gh

    (google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.gke-gcloud-auth-plugin ])
    awscli2
    azure-cli

    kubelogin

    opcua-commander
    # opcua-client-gui

    harlequin

    inputs.macshot-flake.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.gwn.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.hunk-gh-import-review.packages.${pkgs.stdenv.hostPlatform.system}.default

    # (pkgs.callPackage "${inputs.cognite-infra}/tools/nk/nk.nix" { })
  ];

}
