{ pkgs, ... }: {
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Augustine Theodore";
        email = "mail@augtheo.com";
      };
    };

    includes = [{
      condition = "gitdir:~/projects/cognitedata/";
      contents = { user.email = "augustine.theodore@cognite.com"; };
    }];
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      line-numbers = true;
      side-by-side = false;
    };
  };
}
