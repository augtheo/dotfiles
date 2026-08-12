{ inputs, ... }: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.augtheo = {
      imports = [
        inputs.hunk.homeManagerModules.default
        ./home.nix
      ];
    };
  };
}
