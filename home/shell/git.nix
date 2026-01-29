{ pkgs, ... }: {
  programs.git = {
    enable = true;
    userName = "Augustine Theodore";
    userEmail = "mail@augtheo.com"; # Your global default

    includes = [
      {
        condition = "gitdir:~/projects/cognitedata/";
        contents = { user.email = "augustine.theodore@cognite.com"; };
      }
    ];
  };
}
