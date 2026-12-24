{
  pkgs,
  inputs,
  theme,
  ...
}:
let
  tomlFormat = pkgs.formats.toml { };

  themeName = theme.vicinae.meta.name;
  themeFile = tomlFormat.generate "${themeName}.toml" theme.vicinae;
in
{

  imports = [ inputs.vicinae.homeManagerModules.default ];

  xdg.dataFile."vicinae/themes/${themeName}.toml".source = themeFile;

  services.vicinae = {
    enable = true;
    systemd = {
      enable = true;
      autoStart = true; # default: false
      environment = {
        USE_LAYER_SHELL = 1;
      };
    };
    settings = {
      close_on_focus_loss = true;
      consider_preedit = true;
      pop_to_root_on_close = true;
      favicon_service = "twenty";
      search_files_in_root = true;
      font = {
        normal = {
          size = theme.fontSize;
          normal = theme.fontName;
        };
      };
      theme = {
        light = {
          name = "vicinae-light";
          icon_theme = "default";
        };
        dark = {
          name = themeName;
          icon_theme = "default";
        };
      };
      launcher_window = {
        opacity = 0.98;
      };
    };
    extensions =
      (with inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
        wifi-commander
        hypr
        nix
        power-profile
      ])
      ++ (with inputs.vicinae-extensions-old.packages.${pkgs.stdenv.hostPlatform.system}; [
        bluetooth
      ]);
  };
}
