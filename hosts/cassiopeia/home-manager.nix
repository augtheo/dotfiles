{ inputs, ... }: {
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "bak";
    extraSpecialArgs = { inherit inputs; };
    users."augustine.theodore@cognitedata.com" = {
      imports = [
        inputs.mac-app-util.homeManagerModules.default
        inputs.hunk.homeManagerModules.default
        ./home.nix
      ];
    };
  };
}
