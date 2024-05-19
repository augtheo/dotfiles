{
  description = "An attempt at declaring my computing requirements";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = inputs@{ self, nixpkgs, home-manager, nixos-generators, ... }:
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
              home-manager.users.augtheo = import ./hosts/nebula/home.nix;
            }
          ];
        };

        whirlpool = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/whirlpool/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.augtheo = import ./hosts/whirlpool/home.nix;
            }
          ];
        };
      };

      digitalocean_whirlpool = nixos-generators.nixosGenerate {
        inherit system;
        format = "do";
        modules = [
          ./hosts/whirlpool/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.augtheo = import ./hosts/whirlpool/home.nix;
          }
        ];
      };

      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          nil
          nixfmt
          vscode-langservers-extracted
          nodePackages.bash-language-server
        ];
      };
    };
}
