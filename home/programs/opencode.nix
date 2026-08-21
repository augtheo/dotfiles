{ pkgs, ... }:
{
  home.sessionVariables.OPENCODE_DISABLE_LSP_DOWNLOAD = "true";

  programs.opencode = {
    enable = true;
    package = pkgs.opencode;
    settings = {
      # plugin = [ "opencode-claude-code" ];
      lsp = true;
    };
    tui = {
      theme = "catppuccin";
    };
  };
}
