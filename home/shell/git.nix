{ theme, user, ... }:
{
  catppuccin.delta.enable = true;

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = user.fullName;
        inherit (user) email;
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
      theme = "catppuccin-${theme.flavor}";
      line_numbers = true;
      agent_notes = true;
    };
  };
}
