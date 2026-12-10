{ pkgs, lib, ... }:
let
  catppuccinMochaMauve = builtins.fromJSON (
    builtins.readFile (
      pkgs.runCommand "catppuccin-lazygit-mocha-mauve.json" {
        src = pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/catppuccin/lazygit/main/themes/mocha/mauve.yml";
          hash = "sha256-rHLegBcTV0DbMyOzhwphNn+inbhSwcilrdoUevnb5uc=";
        };
        nativeBuildInputs = [ pkgs.yq-go ];
      } "yq -o=json . \"$src\" > \"$out\""
    )
  );
in
{
  programs.lazygit = {
    enable = true;
    settings = lib.recursiveUpdate { gui = catppuccinMochaMauve; } {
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
            pager = "delta --dark --paging=never";
          }
        ];
      };

      promptToReturnFromSubprocess = false;
    };
  };
}
