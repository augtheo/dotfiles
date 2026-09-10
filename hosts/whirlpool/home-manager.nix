{ inputs, ... }: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.augtheo = {
      imports = [ ./home.nix ];
    };
  };
}
