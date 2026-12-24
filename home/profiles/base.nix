# Every host: identity, shell, editor, theming plumbing.
{
  config,
  inputs,
  lib,
  pkgs,
  theme,
  user,
  ...
}:
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
    inputs.hunk.homeManagerModules.default
    ../shell
  ];

  home = {
    stateVersion = lib.mkDefault "24.11";
    username = user.name;
    homeDirectory = user.home;
    sessionVariables.EDITOR = "nvim";
    packages = [
      inputs.neovim.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs.gh
    ];
  };

  catppuccin = {
    enable = true;
    autoEnable = false;
    inherit (theme) flavor accent;
    bat.enable = true;
  };

  programs = {
    bat.enable = true;
    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };
    nh = {
      enable = true;
      flake = "${config.home.homeDirectory}/projects/augtheo/dotfiles/main";
    };
  };
}
