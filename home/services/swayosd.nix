{ config, pkgs, ... }:
let
  # Catppuccin Mocha. mocha.nix stores colours as hyprland "rgb(rrggbb)" strings,
  # not CSS, so the hex values are inlined here (same approach as swaync.nix).
  style = pkgs.writeText "swayosd-style.css" ''
    window#osd {
      border-radius: 16px;
      border: 2px solid #313244;
      background: #1e1e2e;
    }

    window#osd #container {
      margin: 16px;
    }

    window#osd image,
    window#osd label {
      color: #cdd6f4;
    }

    window#osd progressbar:disabled,
    window#osd image:disabled {
      opacity: 0.5;
    }

    window#osd progressbar {
      min-height: 8px;
      border-radius: 999px;
      background: transparent;
      border: none;
    }

    window#osd trough {
      min-height: 8px;
      border-radius: 999px;
      border: none;
      background: #313244;
    }

    window#osd progress {
      min-height: 8px;
      border-radius: 999px;
      border: none;
      background: #cba6f7;
    }
  '';
in
{
  # swayosd-server renders the on-screen slider; swayosd-client (used in the
  # hyprland keybinds) sends it brightness / volume / caps-lock events.
  home.packages = [ pkgs.swayosd ];

  systemd.user.services.swayosd = {
    Unit = {
      Description = "swayosd on-screen-display server";
      PartOf = [ config.wayland.systemd.target ];
      After = [ config.wayland.systemd.target ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.swayosd}/bin/swayosd-server --style ${style}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ config.wayland.systemd.target ];
  };
}
