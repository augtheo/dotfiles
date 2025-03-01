{
  description = "An attempt at declaring my computing requirements";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-colors.url = "github:misterio77/nix-colors";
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
      getDefaultModules = hostname: [
        ./hosts/${hostname}/configuration.nix
        home-manager.nixosModules.home-manager
        (homeConfig hostname)
      ];
      createNixosConfig = hostname: additionalModules: specialArgs:
        nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = (getDefaultModules hostname) ++ additionalModules;
        };
    in {

      nixosConfigurations = {
        nebula = createNixosConfig "nebula" [ ] { inherit inputs; };
        whirlpool = createNixosConfig "whirlpool" [
          "${nixpkgs}/nixos/modules/virtualisation/digital-ocean-config.nix"
        ] { inherit www; };
      };

      nebula_live = nixos-generators.nixosGenerate {
        inherit system;
        format = "iso";
        modules = getDefaultModules "nebula_live";
      };

      whirlpool_do = nixos-generators.nixosGenerate {
        inherit system;
        format = "do";
        modules = getDefaultModules "whirlpool";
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
