{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isLinux system;
in
{
  imports = [ inputs.textfox.homeManagerModules.default ];

  config = lib.mkMerge [
    {
      textfox = {
        enable = true;
        profiles = [ "augtheo" ];
        config = {
          displayTitles = false;
          newtabLogo = "";
        };
      };
      programs.firefox = {
        enable = true;
        nativeMessagingHosts = [ pkgs.tridactyl-native ];
        policies = {
          AppAutoUpdate = false; # Disable automatic application update
          BackgroundAppUpdate = false; # Disable automatic application update in the background, when the application is not running.
          BlockAboutProfiles = true;
          BlockAboutSupport = true;
          CaptivePortal = false;
          DisableAppUpdate = true;
          DisableFeedbackCommands = true;
          DisableFirefoxStudies = true;
          DisableFirefoxAccounts = true; # Disable Firefox Sync
          DisableForgetButton = true; # Thing that can wipe history for X time, handled differently
          DisableMasterPasswordCreation = true; # To be determined how to handle master password
          DisableProfileImport = true; # Purity enforcement: Only allow nix-defined profiles
          DisableProfileRefresh = true; # Disable the Refresh Firefox button on about:support and support.mozilla.org
          DisableSetDesktopBackground = true; # Remove the “Set As Desktop Background…” menuitem when right clicking on an image, because Nix is the only thing that can manage the backgroud
          DisableSystemAddonUpdate = true; # Do not allow addon updates
          DisplayMenuBar = "default-off"; # Whether to show the menu bar
          DisablePocket = true;
          DisableTelemetry = true;
          DisableFormHistory = true;
          DisablePasswordReveal = true;
          # DNSOverHTTPS = {
          #   Enabled = true;
          #   ProviderURL = "https://dns.augtheo.com/dns-query";
          #   Locked = true;
          #   ExcludedDomains = [ ];
          #   Fallback = false;
          # };
          DontCheckDefaultBrowser = true; # Stop being attention whore
          HardwareAcceleration = true; # Re-enabled for performance (biggest speed win)
          OfferToSaveLogins = false; # Managed by Bitwarden instead
          EnableTrackingProtection = {
            Value = true;
            Locked = true;
            Cryptomining = true;
            Fingerprinting = true;
            EmailTracking = true;
          };
          EncryptedMediaExtensions = {
            Enabled = true;
            Locked = true;
          };
          # ExtensionUpdate = false; # Purity Enforcement: Do not update extensions

          FirefoxHome = {
            Search = false;
            TopSites = true;
            SponsoredTopSites = false; # Fuck you
            Highlights = true;
            Pocket = false;
            SponsoredPocket = false; # Fuck you
            Snippets = false;
            Locked = true;
          };
          FirefoxSuggest = {
            WebSuggestions = false;
            SponsoredSuggestions = false; # Fuck you
            ImproveSuggest = false;
            Locked = true;
          };
          NoDefaultBookmarks = true; # Do not set default bookmarks
          PasswordManagerEnabled = false; # Managed by Bitwarden
          # PDFjs = {
          # 	Enabled = false; # Fuck No, HELL NO
          # 	EnablePermissions = false;
          # };
          # Permissions = {
          # 	Camera = {
          # 		Allow = [https =//example.org,https =//example.org =1234];
          # 		Block = [https =//example.edu];
          # 		BlockNewRequests = true;
          # 		Locked = true
          # 	};
          # 	Microphone = {
          # 		Allow = [https =//example.org];
          # 		Block = [https =//example.edu];
          # 		BlockNewRequests = true;
          # 		Locked = true
          # 	};
          # 	Location = {
          # 		Allow = [https =//example.org];
          # 		Block = [https =//example.edu];
          # 		BlockNewRequests = true;
          # 		Locked = true
          # 	};
          # 	Notifications = {
          # 		Allow = [https =//example.org];
          # 		Block = [https =//example.edu];
          # 		BlockNewRequests = true;
          # 		Locked = true
          # 	};
          # 	Autoplay = {
          # 		Allow = [https =//example.org];
          # 		Block = [https =//example.edu];
          # 		Default = allow-audio-video | block-audio | block-audio-video;
          # 		Locked = true
          # 	};
          # };
          PictureInPicture = {
            Enabled = true;
            Locked = true;
          };
          PromptForDownloadLocation = true;
          SanitizeOnShutdown = {
            Cache = false; # Keep disk cache across restarts for speed
            Cookies = false;
            Downloads = true;
            FormData = true;
            History = false;
            Sessions = false;
            SiteSettings = false;
            OfflineApps = true;
            Locked = true;
          };
          SearchBar = "unified";
          SearchSuggestEnabled = false;
          ShowHomeButton = true;
          StartDownloadsInTempDirectory = true; # For speed? May fuck up the system on low ram
          UserMessaging = {
            ExtensionRecommendations = false; # Don’t recommend extensions while the user is visiting web pages
            FeatureRecommendations = false; # Don’t recommend browser features
            Locked = true; # Prevent the user from changing user messaging preferences
            MoreFromMozilla = false; # Don’t show the “More from Mozilla” section in Preferences
            SkipOnboarding = true; # Don’t show onboarding messages on the new tab page
            UrlbarInterventions = false; # Don’t offer suggestions in the URL bar
            WhatsNew = false; # Remove the “What’s New” icon and menuitem
          };
          UseSystemPrintDialog = true;
        };
        profiles = {
          augtheo = {
            search = {
              force = true;
              privateDefault = "ddg";
              default = "Kagi";
              order = [
                "Kagi"
                "ddg"
                "google"
              ];
              engines = {
                "Kagi" = {
                  urls = [ { template = "https://kagi.com/search?q={searchTerms}"; } ];
                  icon = "https://kagi.com/favicon.ico";
                };
                "Nix Packages" = {
                  urls = [
                    {
                      template = "https://search.nixos.org/packages";
                      params = [
                        {
                          name = "type";
                          value = "packages";
                        }
                        {
                          name = "query";
                          value = "{searchTerms}";
                        }
                      ];
                    }
                  ];
                  icon = "${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg";
                  definedAliases = [ "@np" ];
                };

                "NixOS Wiki" = {
                  urls = [
                    {
                      template = "https://wiki.nixos.org/index.php?search={searchTerms}";
                    }
                  ];
                  icon = "https://wiki.nixos.org/favicon.ico";
                  updateInterval = 24 * 60 * 60 * 1000; # every day
                  definedAliases = [ "@nw" ];
                };
              };
            };
            settings = {
              "extensions.autoDisableScopes" = 0;
              "ui.systemUsesDarkTheme" = 1;
              "layout.css.prefers-color-scheme.content-override" = 0;

              # Network throughput
              "network.http.max-connections" = 1800;
              "network.http.max-persistent-connections-per-server" = 12;
              "network.http.http3.enabled" = true;
              "network.dnsCacheEntries" = 4000;
              "network.dnsCacheExpiration" = 900;
              "network.prefetch-next" = true;

              # Disk cache: don't compress (faster reads/writes, more disk)
              "browser.cache.disk.compression" = "none";
              "browser.cache.memory.capacity" = 524288;

              # Content processes (trades RAM for snappier many-tab browsing)
              "dom.ipc.processCount" = 8;

              # Cut session-store disk churn to every 5 min
              "browser.sessionstore.interval" = 300000;
            };
            id = 0;
            containersForce = true;
            containers = {
              shopping = {
                color = "blue";
                icon = "cart";
                id = 2;
              };
              banking = {
                color = "green";
                icon = "dollar";
                id = 3;
              };
            };
            extensions.packages = with inputs.firefox-addons.packages.${system}; [
              bitwarden
              multi-account-containers
              ublock-origin
              sponsorblock
              tridactyl
            ];
          };
        };

      };

      xdg.configFile."tridactyl/tridactylrc".text = ''
        set editorcmd ${lib.getExe config.programs.kitty.package} -e ${
          lib.getExe inputs.neovim.packages.${system}.default
        }
      '';
    }

    (lib.mkIf isLinux {
      programs.firefox = {
        configPath = ".mozilla/firefox";
        profiles.augtheo.settings = {
          "media.ffmpeg.vaapi.enabled" = true;
          "widget.use-xdg-desktop-portal.file-picker" = 1;
        };
      };

      xdg.mimeApps.enable = true;
      xdg.mimeApps.defaultApplications = lib.genAttrs [
        "text/html"
        "text/xml"
        "application/xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "x-scheme-handler/about"
        "x-scheme-handler/unknown"
      ] (_: "firefox.desktop");
    })
  ];
}
