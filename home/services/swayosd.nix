{ pkgs, ... }:
let
  theme = (import ./../../themes/mocha.nix) { };
  c = theme.css;
  # Catppuccin Mocha, projected through the theme module's css adapter.
  style = pkgs.writeText "swayosd-style.css" ''
    window#osd {
      border-radius: 16px;
      border: 2px solid ${c.surface};
      background: ${c.bg};
    }

    window#osd #container {
      margin: 16px;
    }

    window#osd image,
    window#osd label {
      color: ${c.text};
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
      background: ${c.surface};
    }

    window#osd progress {
      min-height: 8px;
      border-radius: 999px;
      border: none;
      background: ${c.accent};
    }
  '';
in
{
  # swayosd-server renders the on-screen slider; swayosd-client (used in the
  # hyprland keybinds) sends it brightness / volume / caps-lock events.
  services.swayosd = {
    enable = true;
    stylePath = style;
  };
}
