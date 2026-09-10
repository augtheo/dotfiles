{ ... }: {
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

      pager.diff = "hunk patch";

      keybindings.prs = [
        {
          key = "R";
          name = "review in gwn";
          command = "gwn review {{.RepoPath}} {{.PrNumber}}";
        }
      ];
    };
  };
}
