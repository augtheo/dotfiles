{ ... }:
let
  theme = import ./../../themes/mocha.nix;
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

    # Catppuccin Mocha. mocha.nix stores colours as hyprland "rrggbbaa" strings
    # (e.g. "rgb(cba6f7)"), which is not CSS, so the hex values are inlined here.
    style = ''
      * {
        font-family: "JetBrainsMono Nerd Font", sans-serif;
        font-size: 14px;
      }

      .notification-row {
        outline: none;
      }

      .notification {
        border-radius: 12px;
        margin: 6px 12px;
        padding: 0;
        background: #1e1e2e;
        border: 2px solid #313244;
      }

      .notification.critical {
        border-color: #f38ba8;
      }

      .notification-content {
        padding: 10px;
        color: #cdd6f4;
      }

      .notification-default-action,
      .notification-action {
        background: transparent;
        color: #cdd6f4;
        border: none;
      }

      .notification-action:hover,
      .notification-default-action:hover {
        background: #313244;
      }

      .close-button {
        background: #f38ba8;
        color: #1e1e2e;
        border-radius: 8px;
        margin: 6px;
        padding: 2px 6px;
      }

      .control-center {
        background: #181825;
        border: 2px solid #313244;
        border-radius: 14px;
        margin: 12px;
        padding: 12px;
      }

      .control-center .notification {
        background: #1e1e2e;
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
        color: #cdd6f4;
        font-size: 14px;
      }

      .widget-title {
        color: #cdd6f4;
        font-size: 16px;
        margin: 4px 8px 10px 8px;
      }

      .widget-title > button {
        background: #313244;
        color: #cdd6f4;
        border-radius: 8px;
        padding: 4px 10px;
      }

      .widget-title > button:hover {
        background: #45475a;
      }

      .widget-dnd {
        color: #cdd6f4;
        margin: 4px 8px;
      }

      .widget-dnd > switch {
        background: #313244;
        border-radius: 12px;
      }

      .widget-dnd > switch:checked {
        background: #cba6f7;
      }

      .widget-dnd > switch slider {
        background: #cdd6f4;
        border-radius: 12px;
      }

      progressbar,
      progress,
      trough {
        border-radius: 8px;
      }

      progressbar progress {
        background: #cba6f7;
      }
    '';
  };
}
