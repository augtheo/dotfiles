{ pkgs, ... }:
{
  catppuccin.yazi = {
    enable = true;
    accent = "green";
  };

  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "yy";
    plugins = {
      inherit (pkgs.yaziPlugins) full-border;
    };
    initLua = ''
      require("full-border"):setup {
        type = ui.Border.PLAIN,
      }
    '';
  };
}
