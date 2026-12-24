# `nix fmt` formats/lints the repo; `nix flake check` fails if it would change anything.
{
  projectRootFile = "flake.nix";

  programs = {
    nixfmt.enable = true;
    deadnix = {
      enable = true;
      # Leave `{ config, pkgs, ... }:` module headers alone; flag dead bindings only.
      no-lambda-pattern-names = true;
    };
    statix.enable = true;
    shellcheck.enable = true;
  };

  # The packaged scripts have no shebang; writeShellApplication runs them with bash.
  settings.formatter.shellcheck.options = [
    "--shell"
    "bash"
  ];
}
