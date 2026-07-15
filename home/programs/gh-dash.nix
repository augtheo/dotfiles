{ pkgs, ... }:
let
  yamlFormat = pkgs.formats.yaml { };
in {
  home.packages = [ pkgs.gh-dash ];

  xdg.configFile."gh-dash/config.yml".source = yamlFormat.generate "gh-dash-config.yml" {
    prSections = [
      { title = "My Pull Requests"; filters = "is:open author:@me"; }
      { title = "Needs My Review"; filters = "is:open review-requested:@me"; }
      { title = "Involved"; filters = "is:open involves:@me -author:@me"; }
    ];

    repoPaths = {
      "cognitedata/*" = "~/projects/cognitedata/*";
      "augtheo/*" = "~/projects/augtheo/*";
    };

    pager.diff = "hunk patch";

    keybindings.prs = [
      {
        key = "R";
        name = "review in gwn";
        command = "gwn review {{.RepoPath}} {{.PrNumber}}";
      }
    ];
  };
}
