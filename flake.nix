{
  description = "An attempt at declaring my computing requirements";

  inputs = {

    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # nixpkgs.url = "github:nixos/nixpkgs/nixos-24.05";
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
      homeConfig = hostname: {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.augtheo = import ./hosts/${hostname}/home.nix;
      };
      getModules = hostname: [
        ./hosts/${hostname}/configuration.nix
        home-manager.nixosModules.home-manager
        (homeConfig hostname)
      ];
      createNixosConfig = hostname: modules:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = (getModules hostname) ++ modules;
        };
    in {

      nixosConfigurations = {
        nebula = createNixosConfig "nebula" [ ];
        whirlpool = createNixosConfig "whirlpool" [
          "${nixpkgs}/nixos/modules/virtualisation/digital-ocean-config.nix"
        ];
      };

      whirlpool_do = nixos-generators.nixosGenerate {
        inherit system;
        format = "do";
        modules = getModules "whirlpool";
      };

      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          nil
          nixfmt-classic
          vscode-langservers-extracted
          nodePackages.bash-language-server
        ];
      };
    };
}
