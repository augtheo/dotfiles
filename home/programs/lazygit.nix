{
  config,
  lib,
  theme,
  ...
}:
{
  catppuccin.lazygit.enable = true;

  programs.lazygit = {
    enable = true;
    settings = {
      gui = {
        nerdFontsVersion = "3";
        showFileTree = true;
        showListFooter = true;
        showRandomTip = false;
        mouseEvents = true;
        border = "single";
      };

      git = {
        autoFetch = true;
        autoRefresh = true;
        parseEmoji = true;
        pagers = [
          {
            name = "hunk";
            colorArg = "never";
            pager = "${lib.getExe' config.programs.hunk.package "hunk"} pager";
          }
          {
            name = "delta";
            colorArg = "always";
            pager = "${lib.getExe config.programs.delta.package} --${
              if theme.dark then "dark" else "light"
            } --paging=never";
          }
        ];
      };

      promptToReturnFromSubprocess = false;
    };
  };
}
