{ pkgs, inputs, ... }:
let
  upstream = inputs.opencode-flake.packages.${pkgs.stdenv.hostPlatform.system}.opencode;
  # Upstream's aarch64-darwin node_modules hash in nix/hashes.json is stale for v2.3.2.
  opencode =
    if pkgs.stdenv.hostPlatform.system == "aarch64-darwin" then
      upstream.override {
        node_modules = upstream.node_modules.override {
          hash = "sha256-YA4sbIZAd+urx4/9sQZhz+KFVX2G1xUJ3/5cskFpnVE=";
        };
      }
    else
      upstream;
in
{
  programs.opencode = {
    enable = true;
    package = opencode;
    cli.theme.name = "catppuccin";
  };
}
