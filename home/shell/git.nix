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
}
