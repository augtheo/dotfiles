{ pkgs, ... }: {
  programs.k9s = {
    enable = true;

    skins.catppuccin-mocha = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/catppuccin/k9s/main/dist/catppuccin-mocha.yaml";
      hash = "sha256-rwkJQa7wiZ6Eb3wy4IilNov1iHI7dDTUTFq79Tw52pc=";
    };

    settings.k9s.ui.skin = "catppuccin-mocha";
  };
}
