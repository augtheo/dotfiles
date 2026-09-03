{ ... }:
let
  theme = (import ./../../themes/mocha.nix) { };
  c = theme.css;
in
{
  services.swaync = {
    enable = true;

    settings = {
      positionX = "right";
      positionY = "top";
      layer = "overlay";
      control-center-layer = "top";
      layer-shell = true;
      cssPriority = "application";
      control-center-width = 380;
      notification-window-width = 380;
      timeout = 5;
      timeout-low = 3;
      timeout-critical = 0;
      notification-icon-size = 48;
      notification-body-image-height = 120;
      notification-body-image-width = 220;
      fit-to-screen = true;
      keyboard-shortcuts = true;
      image-visibility = "when-available";
      widgets = [
        "title"
        "dnd"
        "notifications"
      ];
      widget-config = {
        title = {
          text = "Notifications";
          clear-all-button = true;
          button-text = "Clear All";
        };
        dnd.text = "Do Not Disturb";
      };
    };

    # Catppuccin Mocha, projected through the theme module's css adapter
    # (theme.css: palette "#hex" plus semantic roles).
    style = ''
      :root {
        --border-radius: 0px;
      }

      * {
        font-family: "${theme.fontName}", sans-serif;
        font-size: ${toString theme.fontSize}px;
      }

      .notification-row {
        outline: none;
      }

      .notification {
        border-radius: 0;
        margin: 6px 12px;
        padding: 0;
        background: ${c.bg};
        border: 1px solid ${c.border};
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.25);
      }

      .notification.critical {
        border-color: ${c.danger};
      }

      .notification-content {
        padding: 10px;
        color: ${c.text};
      }

      .notification-default-action,
      .notification-action {
        background: transparent;
        color: ${c.text};
        border: none;
        border-radius: 0;
      }

      .notification-action:hover,
      .notification-default-action:hover {
        background: ${c.surface};
      }

      .close-button {
        background: ${c.danger};
        color: ${c.bg};
        border-radius: 0;
        margin: 6px;
        padding: 2px 6px;
      }

      .control-center {
        background: ${c.mantle};
        border: 1px solid ${c.border};
        border-radius: 0;
        margin: 12px;
        padding: 12px;
        box-shadow: 0 4px 16px rgba(0, 0, 0, 0.35);
      }

      .control-center .notification {
        background: ${c.bg};
      }

      /* The "No Notifications" placeholder. Hide the blurry scaled-up
         icon and keep just the label. */
      .control-center-list-placeholder {
        opacity: 0.5;
      }

      .control-center-list-placeholder image {
        opacity: 0;
        min-width: 0;
        min-height: 0;
      }

      .control-center-list-placeholder label {
        color: ${c.text};
        font-size: ${toString theme.fontSize}px;
      }

      .widget-title {
        color: ${c.text};
        font-size: 16px;
        margin: 4px 8px 10px 8px;
      }

      .widget-title > button {
        background: ${c.surface};
        color: ${c.text};
        border-radius: 0;
        padding: 4px 10px;
      }

      .widget-title > button:hover {
        background: ${c.surface1};
      }

      .widget-dnd {
        color: ${c.text};
        margin: 4px 8px;
      }

      .widget-dnd > switch {
        background: ${c.surface};
        border-radius: 0;
      }

      .widget-dnd > switch:checked {
        background: ${c.accent};
      }

      .widget-dnd > switch slider {
        background: ${c.text};
        border-radius: 0;
      }

      progressbar,
      progress,
      trough {
        border-radius: 0;
      }

      progressbar progress {
        background: ${c.accent};
      }
    '';
  };
}
