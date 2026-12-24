{
  inputs,
  pkgs,
  lib,
  config,
  ...
}:

let
  jira = pkgs.writeShellScriptBin "jira" ''
    set -euo pipefail
    export JIRA_API_TOKEN="$(<"${config.sops.secrets.jira-api-token.path}")"
    exec "${pkgs.jira-cli-go}/bin/jira" "$@"
  '';
in
{
  imports = [

    inputs.home-manager.darwinModules.home-manager
    inputs.mac-app-util.darwinModules.default
    ./sops.nix
    ./aerospace.nix
    ./home-manager.nix
  ];
  environment.systemPackages = [
    pkgs.vim
    pkgs.git
    pkgs.kitty
    pkgs.wget
    jira
  ];

  # Necessary for using flakes on this system.
  nix.settings = {
    experimental-features = "nix-command flakes";
    extra-substituters = [ "https://augtheo.cachix.org" ];
    extra-trusted-public-keys = [
      "augtheo.cachix.org-1:EQwWHlN4raFQXOo9xoJIuXxin8myWBtKHHAU+KB4Ouw="
    ];
  };
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  networking.hostName = "cassiopeia";

  # Enable alternative shell support in nix-darwin.
  # programs.fish.enable = true;

  # Set Git commit hash for darwin-version.
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

  users.users."augustine.theodore@cognitedata.com" = {
    home = "/Users/augustine.theodore@cognitedata.com";
    # isNormalUser = true;
    description = "Augustine Theodore";
    shell = pkgs.zsh;
  };

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = "aarch64-darwin";

}
