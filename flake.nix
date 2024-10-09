{
  description = "An attempt at declaring my computing requirements";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    textfox = {
      url = "github:adriankarlen/textfox";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    www = {
      url = "git+file:///home/augtheo/projects/augtheo/www";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ self, nixpkgs, home-manager, nixos-generators, www
    , spicetify-nix, ... }:
    let
      system = "x86_64-linux";
      # pkgs = nixpkgs.legacyPackages.x86_64-linux.pkgs;
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true; # TODO: Avoid using unfree software
      };
      homeConfig = hostname: {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.augtheo = {
          imports = [ ./hosts/${hostname}/home.nix ];
        };
        home-manager.extraSpecialArgs = { inherit pkgs inputs; };
      };
      getHomeManagerModules = hostname: [
        ./hosts/${hostname}/configuration.nix
        home-manager.nixosModules.home-manager
        (homeConfig hostname)
      ];
      createNixosConfig = hostname: modules: specialArgs:
        nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = (getHomeManagerModules hostname) ++ modules;
        };
    in {

      nixosConfigurations = {
        nebula = createNixosConfig "nebula" [ ] { inherit inputs; };
        whirlpool = createNixosConfig "whirlpool" [
          "${nixpkgs}/nixos/modules/virtualisation/digital-ocean-config.nix"
        ] { inherit www; };

        # nixos = nixpkgs.lib.nixosSystem {
        #   system = "x86_64-linux";
        #   modules = [
        #     ./configuration.nix
        #     home-manager.nixosModules.home-manager
        #     {
        #       home-manager.useGlobalPkgs = true;
        #       home-manager.useUserPackages = true;
        #       home-manager.users.augtheo = import ./home.nix;
        #     }
        #   ];
        # };
      };

      whirlpool_do = nixos-generators.nixosGenerate {
        inherit system;
        format = "do";
        modules = getHomeManagerModules "whirlpool";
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
