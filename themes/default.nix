# themes/default.nix
#
# The theme module: one deep seam for colour data across the desktop. flake.nix
# builds one theme per host (mkHost's `flavor`/`accent`) and passes it to every
# module as the `theme` specialArg; modules never import this file directly.
# Third-party apps with an upstream Catppuccin port are themed via
# catppuccin/nix instead (`catppuccin.<app>.enable`), driven by the same
# flavor/accent.
#
#   themes = import ./themes;
#   mocha  = themes.mocha { };                     # default accent
#   latte  = themes.latte { accent = "pink"; };
#   theme  = themes.mkTheme { flavor = "frappe"; accent = "blue"; };
#
# Each adapter on the resulting attrset projects the palette into a consumer
# representation:
#
#   theme.flavor / theme.accent / theme.dark       -> names + polarity
#   theme.palette  -> { mauve = "cba6f7"; base = "1e1e2e"; ... }   bare hex
#   theme.css      -> { mauve = "#cba6f7"; base = "#1e1e2e"; ... } "#hex" + roles
#   theme.hyprland -> { "$mauve" = "rgb(cba6f7)"; ...; "$accent" = ... } + roles
#   theme.vicinae  -> { meta = ...; colors = { ... }; ... }        full TOML attrset
#
# No pkgs, no store paths: pure data and projections. Consumers own any
# serialisation (vicinae renders the TOML file, callers inline CSS).
let
  # Canonical palette, vendored from github:catppuccin/palette.
  # Each flavor's .colors.<name>.hex is "#rrggbb".
  palette = builtins.fromJSON (builtins.readFile ./palette.json);

  # Flavor default accents: latte favours maroon, the dark flavors mauve.
  defaultAccent = flavor: if flavor == "latte" then "maroon" else "mauve";

  # Semantic roles -> palette names. Defined once, reused by every adapter.
  roleNames = accent: {
    inherit accent;
    bg = "base";
    danger = "red";
    surface = "surface0";
    border = "surface0";
    text = "text";
    muted = "subtext0";
  };

  # Desktop-wide typography. Fonts are orthogonal to color flavor, but they are
  # exposed on every theme so consumers share a single appearance seam.
  # fontPackage takes pkgs so this file stays store-path free; consumers that
  # reference fontName must also install fontPackage. `nix flake check`
  # verifies the package actually provides the family.
  fontName = "JetBrainsMono Nerd Font";
  fontPackage = pkgs: pkgs.nerd-fonts.jetbrains-mono;
  fontSize = 14;

  # Bare hex, no leading "#": { mauve = "cba6f7"; ... }
  bare = flavor: builtins.mapAttrs (_name: c: builtins.substring 1 6 c.hex) palette.${flavor}.colors;

  # Hash-prefixed: { mauve = "#cba6f7"; ... }
  hashed = flavor: builtins.mapAttrs (_name: c: c.hex) palette.${flavor}.colors;

  # CSS adapter: every palette name as "#hex", plus semantic roles.
  mkCss =
    { flavor, accentName }:
    let
      paletteHex = hashed flavor;
      roles = roleNames accentName;
    in
    paletteHex // (builtins.mapAttrs (_: n: paletteHex.${n}) roles);

  # Hyprland adapter: "$name" = "rgb(hex)", "$nameAlpha" = bare hex, plus
  # role aliases in both forms so consumers never re-derive them.
  mkHyprland =
    { flavor, accentName }:
    let
      colors = bare flavor;
      rgb = n: "rgb(${colors.${n}})";
      names = builtins.attrNames colors;
      roles = roleNames accentName;
      roleNamesList = builtins.attrNames roles;
      roleVars = map (r: {
        name = "\$${r}";
        value = rgb roles.${r};
      }) roleNamesList;
      roleAlphas = map (r: {
        name = "\$${r}Alpha";
        value = colors.${roles.${r}};
      }) roleNamesList;
      paletteVars = map (n: {
        name = "\$${n}";
        value = rgb n;
      }) names;
      paletteAlphas = map (n: {
        name = "\$${n}Alpha";
        value = colors.${n};
      }) names;
    in
    builtins.listToAttrs (paletteVars ++ paletteAlphas ++ roleVars ++ roleAlphas);

  # Vicinae adapter: the full {{meta, colors}} TOML attrset (schema carried
  # over from the old handwritten catppuccinMocha). "magenta" and all accent
  # slots follow the active accent.
  mkVicinae =
    { flavor, accentName }:
    let
      c = name: (hashed flavor).${name};
      isDark = palette.${flavor}.dark;
    in
    {
      meta = {
        name = "catppuccin-${flavor}";
        description = "Catppuccin ${palette.${flavor}.name}";
        variant = if isDark then "dark" else "light";
        inherits = if isDark then "vicinae-dark" else "vicinae-light";
      };

      colors = {
        core = {
          accent = c accentName;
          accent_foreground = c "crust";
          background = c "base";
          foreground = c "text";
          secondary_background = c "mantle";
          border = c "surface0";
        };

        main_window.border = c "surface0";
        settings_window.border = c "surface0";

        accents = {
          blue = c "blue";
          green = c "green";
          magenta = c accentName;
          orange = c "peach";
          red = c "red";
          yellow = c "yellow";
          cyan = c "teal";
          purple = c "lavender";
        };

        text = {
          default = c "text";
          muted = c "subtext0";
          danger = c "red";
          success = c "green";
          placeholder = c "overlay0";
          selection = {
            background = c "surface1";
            foreground = c "text";
          };
          links = {
            default = c "blue";
            visited = c accentName;
          };
        };

        input = {
          border = c "surface0";
          border_focus = c accentName;
          border_error = c "red";
        };

        button.primary = {
          background = c "surface0";
          foreground = c "text";
          hover.background = c "surface1";
          focus.outline = c accentName;
        };

        list.item = {
          hover = {
            background = c "surface0";
            foreground = c "text";
          };
          selection = {
            background = c "surface0";
            foreground = c "text";
            secondary_background = c "surface1";
            secondary_foreground = c "text";
          };
        };

        grid.item = {
          background = c "mantle";
          hover.outline = c "surface2";
          selection.outline = c accentName;
        };

        scrollbars.background = c "surface0";

        loading = {
          bar = c accentName;
          spinner = c accentName;
        };
      };
    };

  mkTheme =
    {
      flavor,
      accent ? null,
    }:
    let
      accentName = if accent == null then defaultAccent flavor else accent;
    in
    {
      inherit
        flavor
        fontName
        fontPackage
        fontSize
        ;
      inherit (palette.${flavor}) dark;
      accent = accentName;
      palette = bare flavor;
      css = mkCss { inherit flavor accentName; };
      hyprland = mkHyprland { inherit flavor accentName; };
      vicinae = mkVicinae { inherit flavor accentName; };
    };
in
{
  inherit defaultAccent mkTheme;

  latte =
    {
      accent ? null,
    }:
    mkTheme {
      flavor = "latte";
      inherit accent;
    };

  frappe =
    {
      accent ? null,
    }:
    mkTheme {
      flavor = "frappe";
      inherit accent;
    };

  macchiato =
    {
      accent ? null,
    }:
    mkTheme {
      flavor = "macchiato";
      inherit accent;
    };

  mocha =
    {
      accent ? null,
    }:
    mkTheme {
      flavor = "mocha";
      inherit accent;
    };
}
