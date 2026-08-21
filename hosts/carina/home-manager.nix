{ inputs, ... }: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.augtheo = {
      imports = [
        inputs.hunk.homeManagerModules.default
        inputs.handy.homeManagerModules.default
        ./home.nix
      ];
    };
  };
}
