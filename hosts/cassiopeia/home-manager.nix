{ inputs, ... }: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users."augustine.theodore@cognitedata.com" = { imports = [ ./home.nix ]; };
  };
}
