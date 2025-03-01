{ config, lib, pkgs, www, ... }:
let
  # slinkSrc = pkgs.fetchgit {
  #   url = "https://git.augtheo.com/slink/";
  #   sha256 = "";
  # };
  python-with-packages =
    pkgs.python3.withPackages (pp: with pp; [ markdown pygments ]);
  customCgit = (pkgs.cgit).overrideAttrs (attrs: {
    postInstall = ''
      mkdir -p $out/cgit
      cp ${./../../programs/cgit/assets/augtheo.png} $out/cgit/cgit.png
      cp ${./../../programs/cgit/assets/favicon.ico} $out/cgit/favicon.ico
      cp ${./../../programs/cgit/cgit.css} $out/cgit/cgit.css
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
in {

  networking.hostName = "whirlpool";
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 80 443 853 ];

  time.timeZone = "Asia/Kolkata";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [ "en_US.UTF-8/UTF-8" ];
  };

  users.users.augtheo = {
    isNormalUser = true;
    description = "Augustine Theodore";
    extraGroups = [ "networkmanager" "wheel" "docker" "cgit" ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDrL/eBue2PzRz1mEv9DhWi7pwx+u7tfoF7JZPJm7bAmHxRF8riy5UQD5Sr2j1II45a6ctd/5DuEim1SOa2xxE0ZBaflkZoJtonQSUY0C2QE9F0gdWtpkKqwhdCaWVM00y+7AJmnc6m7WbUbMBlFbqiyssnAPYO9D8+ljDq5XZcuuu89hGf2K5yn70R3kd2pe8qs7oOLFeCDyY+bHmNPVsHruvgKIP6nAXb0H1gFAh0jY14k34mnms/A/KCG2msgdxJ+2uTxtSTRtwewF43AC6K+mrD/8+A13c1CzeS1Xrhv5+COsDw3wy9Sw9ZaEdndK238ZZNLQg18ksK2Y9xk7Ul augtheo@nebula"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIPLDm/mXLTqyEb/G+85j0dPTEg6SBdOCGO/GPAMGlD8 u0_a230@localhost"
    ];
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
      upstreams = { groups = { default = [ "1.1.1.1" ]; }; };
      blocking = {
        denylists = {
          ads = [
            "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/domains/pro.txt"
          ];
        };
        clientGroupsBlock = { default = [ "ads" ]; };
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
        locations."/" = { return = "404"; };
      };
      "slnk.lol" = {
        forceSSL = true;
        enableACME = true;
        locations = {
          "=/" = { return = "301 /app"; };
          "/app/".proxyPass = "http://localhost:5000";
          "/".proxyPass = "http://localhost:8060";
        };
      };
      "slink.augtheo.com" = {
        forceSSL = true;
        enableACME = true;
        locations."/" = { return = "301 https://slnk.lol$request_uri"; };
      };
      "augtheo.com" = {
        forceSSL = true;
        enableACME = true;
        root = "${www.defaultPackage.x86_64-linux.outPath}/var/www/augtheo.com";
      };
      "git.augtheo.com" = {
        enableACME = true;
        forceSSL = true;
      };
      "dns.augtheo.com" = {
        enableACME = true;
        forceSSL = true;
        locations = { "/".proxyPass = "http://localhost:4000"; };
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
  #       "VITE_CLERK_PUBLISHABLE_KEY="
  #     ]; # TODO: Use a secret management tool
  #     ExecStart =
  #       "${pkgs.docker-compose}/bin/docker-compose -p slink up --build -d ";
  #     ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
  #     WorkingDirectory = "";
  #     Restart = "always";
  #     RemainAfterExit = true;
  #   };
  # };

  virtualisation.docker.enable = true;

  system.stateVersion = "23.11";
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "spotify"
      "nvidia-x11"
      "nvidia-settings"
    ];
}
