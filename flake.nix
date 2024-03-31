{
  description = "An attempt at declaring my computing requirements";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager";
    };
  };
  outputs = inputs@{ self, nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.x86_64-linux.pkgs;
    in {
      nixosConfigurations = {
        nebula = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/nebula/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.augtheo = import ./home.nix;
            }
          ];
        };
      };

      devShells.${system}.nix-devel = pkgs.mkShell {
        buildInputs = with pkgs; [
          nil
          nixfmt
          nodePackages.vscode-json-languageserver
        ];
      };
    };
}
