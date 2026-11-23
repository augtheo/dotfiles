{
  description = "An attempt at declaring my computing requirements";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # Tooling & Infrastructure
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware";

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Applications & Theming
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
    # TODO: re-enable when Codeberg is back up
    # neovim = {
    #   url = "github:augtheo/neovim";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    gwn = {
      url = "github:augtheo/gwn";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hunk = {
      url = "github:modem-dev/hunk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hunk-gh-import-review = {
      url = "github:augtheo/hunk-gh-import-review";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    handy = {
      url = "github:cjpais/Handy";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    macshot-flake = {
      url = "github:augtheo/macshot-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Local Projects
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

    # Darwin & Extensions
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae-extensions-old = {
      url = "github:vicinaehq/extensions/e01fe274f037e4d2b7436718258fa898f80dc4b2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae = {
      url = "github:vicinaehq/vicinae";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-firefox-darwin = {
      url = "github:bandithedoge/nixpkgs-firefox-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mac-app-util = {
      url = "github:hraban/mac-app-util";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.cl-nix-lite.inputs.nixpkgs.follows = "nixpkgs";
    };

    # cognite-infra = {
    #   url = "github://cognitedata/infrastructure/nk-nixify";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opencode-flake = {
      url = "github:anomalyco/opencode?ref=v2.3.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Agent skills shared between Claude Code and opencode
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cursor-plugins = {
      url = "github:cursor/plugins";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };

    # envoluntary = {
    #   url = "github:dfrankland/envoluntary";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   inputs.home-manager.follows = "home-manager";
    #   inputs.rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
    # };

  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nixos-generators,
      nix-darwin,
      ...
    }:
    let
      # --- Configuration Helpers ---
      supportedSystems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      allowUnfreeList = [
        "spotify"
        "google-chrome"
        "steam"
        "claude-code"
        "steam-unwrapped"
        "nvidia-x11"
        "nvidia-settings"
        "copilot.vim"
        "replace"
      ];

      mkPkgs =
        { system, overlays }:
        import nixpkgs {
          inherit system overlays;
          config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) allowUnfreeList;
        };

      # Logic for creating a configuration (NixOS or Darwin)
      mkHost =
        {
          hostname,
          system,
          builder,
          extraModules ? [ ],
          overlays,
        }:
        let
          pkgs = mkPkgs { inherit system overlays; };
        in
        builder {
          inherit system;
          specialArgs = {
            inherit inputs;
          };
          modules = [
            ./hosts/${hostname}/configuration.nix
            ({ ... }: {
              nixpkgs.pkgs = pkgs;
            })
          ]
          ++ extraModules;
        };

    in
    {
      # --- NixOS Hosts ---
      nixosConfigurations = {
        carina = mkHost {
          hostname = "carina";
          system = "x86_64-linux";
          builder = nixpkgs.lib.nixosSystem;
          extraModules = [
            inputs.nixos-hardware.nixosModules.lenovo-thinkpad-p14s-intel-gen5
          ];
          overlays = [
            inputs.firefox.overlays.default
            inputs.opencode-flake.overlays.default
          ];
        };

        # Whirlpool: Shared logic for the system and the image
        whirlpool = mkHost {
          hostname = "whirlpool";
          system = "x86_64-linux";
          builder = nixpkgs.lib.nixosSystem;
          overlays = [ ];
          extraModules = [
            "${nixpkgs}/nixos/modules/virtualisation/digital-ocean-config.nix"
          ];
        };
      };

      # --- Darwin Hosts ---
      darwinConfigurations = {
        cassiopeia = mkHost {
          hostname = "cassiopeia";
          system = "aarch64-darwin";
          builder = nix-darwin.lib.darwinSystem;
          overlays = [
            inputs.nixpkgs-firefox-darwin.overlay
            inputs.claude-code.overlays.default
            inputs.opencode-flake.overlays.default
          ];
        };
      };

      # --- Images ---
      whirlpoolImage = nixos-generators.nixosGenerate {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        format = "do";
        # Extracting the modules from the existing config to ensure parity
        modules = self.nixosConfigurations.whirlpool._module.args.modules;
      };

      # --- Development Shells (Multi-platform) ---
      devShells = forAllSystems (
        system:
        let
          pkgs = mkPkgs {
            inherit system;
            overlays = [ ];
          };
        in
        {
          default = pkgs.mkShell {
            buildInputs = with pkgs; [
              nil
              nixfmt
              vscode-langservers-extracted
              bash-language-server
            ];
          };
        }
      );

      # Optional: Add a formatter so 'nix fmt' works on the whole repo
      formatter = forAllSystems (
        system:
        (mkPkgs {
          inherit system;
          overlays = [ ];
        }).nixfmt
      );

      # --- Theme module interface checks ---
      checks = forAllSystems (
        system:
        let
          pkgs = mkPkgs {
            inherit system;
            overlays = [ ];
          };
          themes = import ./themes;
          mocha = themes.mocha { };
          latte = themes.latte { };
          assertions = {
            hyprland-accent-var = mocha.hyprland."$accent" == "rgb(cba6f7)";
            hyprland-alpha-var = mocha.hyprland."$mauveAlpha" == "cba6f7";
            hyprland-role-alias = mocha.hyprland."$border" == "rgb(313244)";
            css-accent-role = mocha.css.accent == "#cba6f7";
            css-border-role = mocha.css.border == "#313244";
            css-muted-role = mocha.css.muted == "#a6adc8";
            css-raw-palette = mocha.css.mauve == "#cba6f7";
            palette-bare-hex = mocha.palette.base == "1e1e2e";
            vicinae-core-accent = mocha.vicinae.colors.core.accent == "#cba6f7";
            vicinae-dark-variant = mocha.vicinae.meta.variant == "dark";
            vicinae-accent-magenta = mocha.vicinae.colors.accents.magenta == "#cba6f7";
            latte-default-accent = latte.accent == "maroon";
            latte-accent-hex = latte.css.accent == "#e64553";
            latte-light-variant = latte.vicinae.meta.variant == "light";
            accent-override = (themes.mocha { accent = "pink"; }).css.accent == "#f5c2e7";
            fontName = mocha.fontName == "JetBrainsMono Nerd Font";
            fontSize = mocha.fontSize == 14;
          };
          failed = builtins.filter (n: !assertions.${n}) (builtins.attrNames assertions);
        in
        {
          themes = pkgs.runCommand "theme-interface-check" { } (
            if failed == [ ] then
              ''
                echo "theme module interface OK (${toString (builtins.length (builtins.attrNames assertions))} assertions passed)" > "$out"
              ''
            else
              builtins.concatStringsSep "\n" (map (n: "echo 'theme check failed: ${n}' >&2") failed)
              + "\necho 'theme module interface check failed' >&2\nexit 1"
          );
        }
      );
    };
}
