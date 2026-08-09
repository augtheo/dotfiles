{
  programs = {
    starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        format = "$directory$git_branch$git_status$character";
        character = {
          success_symbol = "[›](bold green)";
          error_symbol = "[›](bold red)";
        };
        directory = {
          style = "bold cyan";
          truncation_length = 2;
          truncate_to_repo = true;
          truncation_symbol = "…/";
        };
        git_branch = {
          format = " [$branch]($style)";
          style = "purple";
        };
        git_status = {
          format = "[$all_status$ahead_behind]($style) ";
          style = "yellow";
        };
        python.disabled = true;
        nodejs.disabled = true;
        rust.disabled = true;
        golang.disabled = true;
        java.disabled = true;
        ruby.disabled = true;
        package.disabled = true;
        cmd_duration.disabled = true;
        aws.disabled = true;
        gcloud.disabled = true;
        kubernetes.disabled = true;
        docker_context.disabled = true;
      };
    };
  };
}
