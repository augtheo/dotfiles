{
  description = "An attempt at declaring my computing requirements";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    # home-manager = {
    #   url = "git+file:///home/augtheo/projects/augtheo/home-manager";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    firefox = {
      url = "github:nix-community/flake-firefox-nightly";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    textfox = {
      url = "github:adriankarlen/textfox";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zaventro-com = {
      url = "git+file:///home/augtheo/projects/augtheo/zaventro.com";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    www = {
      url = "git+file:///home/augtheo/projects/augtheo/www";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quieres-fumar = {
      url = "git+file:///home/augtheo/projects/augtheo/quieres-fumar";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = { url = "github:mic92/sops-nix"; };
    vicinae-extensions = { url = "github:vicinaehq/extensions";};
    vicinae = {url = "github:vicinaehq/vicinae";};
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs@{ self, nixpkgs, home-manager, nixos-generators, www
    , spicetify-nix, nixos-hardware, nix-darwin, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfreePredicate = pkg:
          builtins.elem (nixpkgs.lib.getName pkg) [
            "spotify"
            "google-chrome"
            "steam"
            "steam-unwrapped"
            "nvidia-x11"
            "nvidia-settings"
          ];

      };
      pkgsDarwin = import nixpkgs {
          system = "aarch64-darwin";
      };
      specialArgs = { inherit inputs pkgs; };
      specialArgsDarwin = { inherit inputs;
      pkgs = pkgsDarwin; };

      homeConfig = hostname: {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.augtheo = {
          imports = [ ./hosts/${hostname}/home.nix ];
        };
        home-manager.extraSpecialArgs = specialArgs;
      };

      # Helper to build the base modules for a host.
      defaultModules = hostname: [
        ./hosts/${hostname}/configuration.nix
        home-manager.nixosModules.home-manager
        (homeConfig hostname)
      ];
    in {

      nixosConfigurations = {
        carina = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = (defaultModules "carina")
            ++ [ nixos-hardware.nixosModules.lenovo-thinkpad-p14s-intel-gen5 ];
        };

        whirlpool = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = (defaultModules "whirlpool") ++ [
            "${nixpkgs}/nixos/modules/virtualisation/digital-ocean-config.nix"
          ];
        };
      };
    darwinConfigurations."cassiopeia" = let 
        system = "aarch64-darwin";
        in
    nix-darwin.lib.darwinSystem {
        specialArgs = specialArgsDarwin;
      modules = [./hosts/cassiopeia/configuration.nix];
    };

      whirlpoolImage = nixos-generators.nixosGenerate {
        inherit system specialArgs;
        format = "do";
        modules = (defaultModules "whirlpool");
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
