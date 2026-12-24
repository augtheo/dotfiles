{ theme, ... }:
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
            pager = "hunk pager";
          }
          {
            name = "delta";
            colorArg = "always";
            pager = "delta --${if theme.dark then "dark" else "light"} --paging=never";
          }
        ];
      };

      promptToReturnFromSubprocess = false;
    };
  };
}
