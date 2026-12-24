{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [ "https://augtheo.cachix.org" ];
    extra-trusted-public-keys = [
      "augtheo.cachix.org-1:EQwWHlN4raFQXOo9xoJIuXxin8myWBtKHHAU+KB4Ouw="
    ];
  };
}
