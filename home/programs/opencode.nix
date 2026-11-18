{ pkgs, inputs, ... }:
{
  home.sessionVariables.OPENCODE_DISABLE_LSP_DOWNLOAD = "true";

  programs.opencode = {
    enable = true;
    package = inputs.opencode-flake.packages.${pkgs.stdenv.hostPlatform.system}.opencode;
    settings = {
      plugin = [ "opencode-claude-code" ];
      lsp = true;
    };
    tui = {
      theme = "catppuccin";
    };
  };
}
