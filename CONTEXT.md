# dotfiles

Declarative computing environments: NixOS hosts (carina, nebula, whirlpool) and nix-darwin (cassiopeia), assembled from system configs, home-manager modules, and shared theme data.

## Language

**Theme module**:
The single seam through which desktop appearance is consumed. Exposes canonical palette data plus format adapters and the shared typography (font name + base size); consumers never hardcode hex values or font strings.
_Avoid_: palette file, colors.nix

**Flavor**:
One of Catppuccin's four colour sets (latte, frappe, macchiato, mocha). The theme module ships all four and can generate a theme for any of them.

**Accent**:
The one highlight colour used across the desktop (e.g. mauve). Each flavor has a default accent; the whole desktop follows it.

**Palette**:
The full set of a flavor's named colours (mauve, base, mantle, surface0, text, …), independent of any format.

**Format adapter**:
A projection of one flavor's palette into a consumer-specific representation (Hyprland vars, CSS hexes, Vicinae TOML).