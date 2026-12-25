{
  pkgs,
  user,
  theme,
  ...
}:
{
  # nix-darwin has no programs.nh module, so GC stays on nix.gc here.
  nix.gc = {
    automatic = true;
    options = "--delete-older-than 14d";
  };
  nix.optimise.automatic = true;

  fonts.packages = [ (theme.fontPackage pkgs) ];

  users.users.${user.name} = {
    inherit (user) home;
    description = user.fullName;
    shell = pkgs.zsh;
  };
}
