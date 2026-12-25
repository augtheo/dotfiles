{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  gh-dash = lib.getExe config.programs.gh-dash.package;
  gwn = lib.getExe inputs.gwn.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  programs.tmux.extraConfig = ''
    bind -n M-d display-popup -E -w 90% -h 85% -b rounded -T " gh-dash " "${gh-dash}"
  '';

  programs.gh-dash = {
    enable = true;

    settings = {
      prSections = [
        {
          title = "My Pull Requests";
          filters = "is:open author:@me";
        }
        {
          title = "Needs My Review";
          filters = "is:open review-requested:@me";
        }
        {
          title = "Involved";
          filters = "is:open involves:@me -author:@me";
        }
      ];

      repoPaths = {
        "cognitedata/*" = "~/projects/cognitedata/*";
        "augtheo/*" = "~/projects/augtheo/*";
      };

      pager.diff = "${lib.getExe' config.programs.hunk.package "hunk"} patch";

      keybindings.prs = [
        {
          key = "R";
          name = "review in gwn";
          command = "${gwn} review {{.RepoPath}} {{.PrNumber}}";
        }
      ];
    };
  };
}
