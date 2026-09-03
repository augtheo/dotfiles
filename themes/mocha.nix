# themes/mocha.nix
#
# Preset entrypoint for the mocha flavor. Importing this file returns the
# callable theme factory:
#
#   theme = (import ./mocha.nix) { };            # default accent (mauve)
#   theme = (import ./mocha.nix) { accent = "pink"; };
#   theme.hyprland  # Hyprland/Hyprlock vars
#   theme.css       # "#hex" + roles for CSS consumers
#   theme.vicinae   # full Catppuccin TOML attrset
#   theme.palette   # bare hex map
#
# See ./default.nix for the full theme module.
(import ./default.nix).mocha
