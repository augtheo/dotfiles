{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  slinkSrc = pkgs.fetchgit {
    url = "https://github.com/augtheo/slink/";
    sha256 = "sha256-DlWy0FmKcZKBXF95aqkhw3Y+/Hpvb8BWz2kS8d+/7jg=";
  };
  quitSrc = pkgs.fetchgit {
    url = "https://github.com/augtheo/quit/";
    sha256 = "sha256-Nky2p/Snac3/dGyh5tbjYGJKXRvR6nqUmS3U3ZoIpaE=";
  };
  python-with-packages = pkgs.python3.withPackages (
    pp: with pp; [
      markdown
      pygments
    ]
  );
  customCgit = (pkgs.cgit).overrideAttrs (attrs: {
    postInstall = ''
      mkdir -p $out/cgit
      cp ${./../../home/programs/cgit/assets/augtheo.png} $out/cgit/cgit.png
      cp ${./../../home/programs/cgit/assets/favicon.ico} $out/cgit/favicon.ico
      cp ${./../../home/programs/cgit/cgit.css} $out/cgit/cgit.css
    '';

    postFixup = ''
      wrapProgram $out/lib/cgit/filters/html-converters/md2html \
      --prefix PATH : "${python-with-packages}/bin" \
      --set PYTHONPATH "${python-with-packages}/${python-with-packages.sitePackages}";

      wrapProgram $out/lib/cgit/filters/syntax-highlighting.py \
      --prefix PATH : "${python-with-packages}/bin" \
      --set PYTHONPATH "${python-with-packages}/${python-with-packages.sitePackages}";
    '';
  });
in
{

  imports = [
    ../common/user/augtheo.nix
    ../common/user/root.nix

    inputs.home-manager.nixosModules.home-manager
    ./home-manager.nix
  ];

  networking.hostName = "whirlpool";
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [
    80
    443
    853
  ];

  time.timeZone = "Asia/Kolkata";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [ "en_US.UTF-8/UTF-8" ];
  };

  programs = {
    zsh.enable = true;
    mosh.enable = true;
  };

  services.cgit = {
    "git.augtheo.com" = {
      enable = true;
      package = customCgit;
      settings = {
        root-title = "augtheo's git repos";
        root-desc = "a mirror of my public git repositories.";
        robots = "noindex, nofollow";
        about-filter = "${customCgit}/lib/cgit/filters/about-formatting.sh";
        source-filter = "${customCgit}/lib/cgit/filters/syntax-highlighting.py";
        remove-suffix = "1";
        readme = ":README.md";
      };
      scanPath = "/var/lib/cgit";
    };
  };
  systemd.services."fcgiwrap-cgit-git.augtheo.com" = {
    serviceConfig = {
      StateDirectory = "cgit";
      StateDirectoryMode = "0770";
    };
  };

  services.blocky = {
    enable = true;
    settings = {
      upstreams = {
        groups = {
          default = [ "1.1.1.1" ];
        };
      };
      blocking = {
        denylists = {
          ads = [
            "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/domains/pro.txt"
          ];
        };
        clientGroupsBlock = {
          default = [ "ads" ];
        };
      };
      ports = {
        dns = 53;
        tls = 853;
        http = 4000;
      };
      # certFile = "/var/lib/acme/dns.augtheo.com/fullchain.pem";
      # keyFile = "/var/lib/acme/dns.augtheo.com/key.pem";
    };
  };

  services.nginx = {
    enable = true;
    recommendedGzipSettings = true;
    recommendedOptimisation = true;
    recommendedProxySettings = true;
    recommendedTlsSettings = true;
    virtualHosts = {
      "\"\"" = {
        default = true;
        rejectSSL = true;
        locations."/" = {
          return = "404";
        };
      };
      "slnk.lol" = {
        forceSSL = true;
        enableACME = true;
        locations = {
          "=/" = {
            return = "301 /app";
          };
          "/app/".proxyPass = "http://localhost:5000";
          "/".proxyPass = "http://localhost:8060";
        };
      };
      "quieres-fumar.augtheo.com" = {
        forceSSL = true;
        enableACME = true;
        root = "${inputs.quieres-fumar.defaultPackage.x86_64-linux.outPath}/var/www/quieres-fumar.augtheo.com";
      };
      "slink.augtheo.com" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = {
          return = "301 https://slnk.lol$request_uri";
        };
      };
      "augtheo.com" = {
        forceSSL = true;
        enableACME = true;
        root = "${inputs.www.defaultPackage.x86_64-linux.outPath}/var/www/augtheo.com";
      };
      "zaventro.com" = {
        forceSSL = true;
        enableACME = true;
        root = "${inputs.zaventro-com.defaultPackage.x86_64-linux.outPath}/var/www/zaventro.com";
      };
      "git.augtheo.com" = {
        enableACME = true;
        forceSSL = true;
      };
      "dns.augtheo.com" = {
        enableACME = true;
        forceSSL = true;
        locations = {
          "/".proxyPass = "http://localhost:4000";
        };
      };
    };
  };

  security.acme = {
    acceptTerms = true;
    defaults.email = "mail+acme@augtheo.com";
  };

  # TODO: Previous instance of service needs to be killed if using the same port
  # systemd.services.slink = {
  #   wantedBy = [ "multi-user.target" ];
  #   after = [ "network.target" ];
  #   serviceConfig = {
  #     Environment = [
  #       "VITE_CLERK_PUBLISHABLE_KEY=pk_live_Y2xlcmsuc2xuay5sb2wk"
  #     ]; # TODO: Use a secret management tool
  #     ExecStart =
  #       "${pkgs.docker-compose}/bin/docker-compose -p slink up --build -d ";
  #     ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
  #     WorkingDirectory = slinkSrc;
  #     Restart = "always";
  #     RemainAfterExit = true;
  #   };
  # };
  #   systemd.services."fumar" = {
  #   description = "Quieres fumar";
  #   wantedBy = [ "multi-user.target" ];
  #   after = [ "network.target" ];
  #   serviceConfig = {
  #     Type = "simple";
  #     Restart = "always";
  #     RestartSec = 10;
  #     ExecStart = "${pkgs.docker-compose}/bin/docker-compose -p fumar up --build -d";
  #     WorkingDirectory = quitSrc;
  #     ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
  #   };
  # };

  virtualisation.docker.enable = true;

  system.stateVersion = "24.11";
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [ "https://augtheo.cachix.org" ];
    extra-trusted-public-keys = [
      "augtheo.cachix.org-1:EQwWHlN4raFQXOo9xoJIuXxin8myWBtKHHAU+KB4Ouw="
    ];
  };
}
