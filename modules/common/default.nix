{ theme, ... }:
{
  imports = [ ./nix.nix ];

  # Ports are opted into individually next to the program they theme.
  catppuccin = {
    enable = true;
    autoEnable = false;
    inherit (theme) flavor accent;
    cache.enable = true;
  };
}
