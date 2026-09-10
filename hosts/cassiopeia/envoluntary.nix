{
  lib,
  pkgs,
  inputs,
  ...
}:
{

  imports = [ inputs.envoluntary.homeModules.default ];

  programs.envoluntary = {
    enable = true;

    enableZshIntegration = true;

    # Optional: provide envoluntary configuration
    config = {
      entries = [
        {
          pattern = "~/projects/cognitedata/muninn/";
          flake_reference = "~/projects/augtheo/nix-dev-shells/muninn";
          impure = true;
        }
      ];
    };
  };
}
