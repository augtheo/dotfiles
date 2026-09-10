{ pkgs, ... }: {
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Augustine Theodore";
        email = "mail@augtheo.com";
      };
    };

    includes = [
      {
        condition = "gitdir:~/projects/cognitedata/";
        contents = {
          user.email = "augustine.theodore@cognite.com";
        };
      }
    ];
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = false;
    options = {
      navigate = true;
      line-numbers = true;
      side-by-side = false;
    };
  };

  programs.hunk = {
    enable = true;
    enableGitIntegration = true;
    enableClaudeIntegration = true;
    settings = {
      theme = "catppuccin-mocha";
      line_numbers = true;
      agent_notes = true;
    };
  };
}
