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

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Applications & Theming
    # No nixpkgs follows: its ports are built with its own pinned toolchain and
    # served from catppuccin.cachix.org.
    catppuccin.url = "github:catppuccin/nix";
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
    neovim = {
      url = "github:augtheo/neovim";
    };
    gwn = {
      url = "github:augtheo/gwn";
    };
    hunk = {
      url = "github:modem-dev/hunk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hunk-gh-import-review = {
      url = "github:augtheo/hunk-gh-import-review";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hex = {
      url = "github:anomalyco/hex";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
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
      nix-darwin,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      supportedSystems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = lib.genAttrs supportedSystems;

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
        {
          system,
          overlays ? [ ],
        }:
        import nixpkgs {
          inherit system;
          overlays = [ self.overlays.default ] ++ overlays;
          config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) allowUnfreeList;
        };

      themes = import ./themes;

      # Identity shared by every host; `home` is derived per platform in mkHost.
      personal = {
        fullName = "Augustine Theodore";
        email = "mail@augtheo.com";
        sshKeys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGdENALlFJy1vgs6dbnicPDfkbWfEDYb9N75ntiAvVo augtheo@carina"
        ];
      };

      # `user` and `theme` are passed as specialArgs to every NixOS, nix-darwin
      # and home-manager module, so nothing below hosts/ hardcodes either.
      mkSpecialArgs =
        {
          system,
          userName,
          flavor,
          accent,
        }:
        let
          isDarwin = lib.hasSuffix "darwin" system;
        in
        {
          inherit inputs;
          user = personal // {
            name = userName;
            home = if isDarwin then "/Users/${userName}" else "/home/${userName}";
          };
          theme = themes.mkTheme { inherit flavor accent; };
        };

      mkHost =
        {
          hostname,
          system,
          userName ? "augtheo",
          flavor ? "mocha",
          accent ? null,
          overlays ? [ ],
          extraModules ? [ ],
        }:
        let
          platform = if lib.hasSuffix "darwin" system then "darwin" else "nixos";
          builder = if platform == "darwin" then nix-darwin.lib.darwinSystem else lib.nixosSystem;
          specialArgs = mkSpecialArgs {
            inherit
              system
              userName
              flavor
              accent
              ;
          };
        in
        builder {
          inherit system specialArgs;
          modules = [
            ./hosts/${hostname}/configuration.nix
            ./modules/common
            ./modules/${platform}
            inputs.home-manager."${platform}Modules".home-manager
            inputs.catppuccin."${platform}Modules".catppuccin
            {
              nixpkgs.pkgs = mkPkgs { inherit system overlays; };
              networking.hostName = hostname;
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = specialArgs;
                users.${userName}.imports = [ ./hosts/${hostname}/home.nix ];
              };
            }
          ]
          ++ extraModules;
        };

      treefmt = forAllSystems (
        system: inputs.treefmt-nix.lib.evalModule (mkPkgs { inherit system; }) ./treefmt.nix
      );
    in
    {
      overlays.default =
        final: prev:
        import ./pkgs {
          inherit (prev) lib;
          inherit (final) callPackage;
        };

      packages = forAllSystems (
        system:
        let
          pkgs = mkPkgs { inherit system; };
        in
        lib.filterAttrs (_: lib.meta.availableOn pkgs.stdenv.hostPlatform) (
          import ./pkgs { inherit (pkgs) lib callPackage; }
        )
      );

      nixosConfigurations = {
        carina = mkHost {
          hostname = "carina";
          system = "x86_64-linux";
          extraModules = [
            inputs.nixos-hardware.nixosModules.lenovo-thinkpad-p14s-intel-gen5
          ];
          overlays = [
            inputs.firefox.overlays.default
            inputs.opencode-flake.overlays.default
          ];
        };

        nebula = mkHost {
          hostname = "nebula";
          system = "x86_64-linux";
          overlays = [ inputs.opencode-flake.overlays.default ];
        };

        whirlpool = mkHost {
          hostname = "whirlpool";
          system = "x86_64-linux";
          extraModules = [
            "${nixpkgs}/nixos/modules/virtualisation/digital-ocean-config.nix"
          ];
        };
      };

      darwinConfigurations = {
        cassiopeia = mkHost {
          hostname = "cassiopeia";
          system = "aarch64-darwin";
          userName = "augustine.theodore@cognitedata.com";
          overlays = [
            inputs.nixpkgs-firefox-darwin.overlay
            inputs.claude-code.overlays.default
            inputs.opencode-flake.overlays.default
          ];
        };
      };

      # Same as `nixos-rebuild build-image --image-variant digital-ocean --flake .#whirlpool`
      whirlpoolImage = self.nixosConfigurations.whirlpool.config.system.build.images.digital-ocean;

      devShells = forAllSystems (
        system:
        let
          pkgs = mkPkgs { inherit system; };
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nil
              nh
              vscode-langservers-extracted
              bash-language-server
              treefmt.${system}.config.build.wrapper
            ];
          };
        }
      );

      formatter = forAllSystems (system: treefmt.${system}.config.build.wrapper);

      checks = forAllSystems (
        system:
        let
          pkgs = mkPkgs { inherit system; };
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
            mocha-is-dark = mocha.dark;
            latte-is-light = !latte.dark;
            accent-override = (themes.mocha { accent = "pink"; }).css.accent == "#f5c2e7";
            fontName = mocha.fontName == "JetBrainsMono Nerd Font";
            fontSize = mocha.fontSize == 14;
          };
          failed = builtins.filter (n: !assertions.${n}) (builtins.attrNames assertions);
        in
        {
          formatting = treefmt.${system}.config.build.check self;
          font-provides-family =
            pkgs.runCommand "font-provides-family"
              {
                nativeBuildInputs = [ pkgs.fontconfig ];
                fontPackage = mocha.fontPackage pkgs;
                inherit (mocha) fontName;
              }
              ''
                export HOME=$TMPDIR FONTCONFIG_FILE=${pkgs.makeFontsConf { fontDirectories = [ ]; }}
                find "$fontPackage" -type f \( -name '*.ttf' -o -name '*.otf' \) \
                  -exec fc-scan --format '%{family}\n' {} + \
                  | tr ',' '\n' | sort -u > families
                if ! grep -qxF "$fontName" families; then
                  echo "theme.fontPackage does not provide family '$fontName'; available:" >&2
                  cat families >&2
                  exit 1
                fi
                touch "$out"
              '';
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
