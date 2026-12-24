{ pkgs, inputs, ... }:
let
  upstream = inputs.opencode-flake.packages.${pkgs.stdenv.hostPlatform.system}.opencode;
  # Upstream's aarch64-darwin node_modules hash in nix/hashes.json is stale for v2.3.2.
  withNodeModules =
    if pkgs.stdenv.hostPlatform.system == "aarch64-darwin" then
      upstream.override {
        node_modules = upstream.node_modules.override {
          hash = "sha256-YA4sbIZAd+urx4/9sQZhz+KFVX2G1xUJ3/5cskFpnVE=";
        };
      }
    else
      upstream;

  # The bun single-file binary comes out of fixupPhase with an ad-hoc signature
  # that no longer matches its contents, so the arm64 kernel SIGKILLs it on the
  # first bad page ("CODE SIGNING: cs_invalid_page ... denying page sending
  # SIGKILL"). Re-sign after everything else has had its turn at the file.
  resign = ''
    for bin in "$out/bin/.opencode-wrapped" "$out/bin/opencode"; do
      if [ -f "$bin" ] && [ ! -L "$bin" ]; then
        codesign -f -s - "$bin"
      fi
    done
  '';

  opencode =
    if pkgs.stdenv.hostPlatform.isDarwin then
      withNodeModules.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
          pkgs.darwin.sigtool
          pkgs.darwin.cctools
        ];
        dontStrip = true;
        # postInstall already runs the binary (to generate completions), so the
        # signature has to be repaired before it, not just in postFixup.
        postInstall = resign + (old.postInstall or "");
        postFixup = (old.postFixup or "") + resign;
      })
    else
      withNodeModules;
in
{
  catppuccin.opencode.enable = true;

  programs.opencode = {
    enable = true;
    package = opencode;
  };
}
