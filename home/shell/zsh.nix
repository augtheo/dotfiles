{ config, pkgs, ... }:
{
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultOptions = [
      "--info=inline"
      "--border=sharp"
      "--margin=1"
      "--preview-window=border-sharp"
    ];
    colors = {
      "bg+" = "#313244";
      bg = "#1e1e2e";
      spinner = "#f5e0dc";
      hl = "#f38ba8";
      fg = "#cdd6f4";
      header = "#f38ba8";
      info = "#cba6f7";
      pointer = "#f5e0dc";
      marker = "#f5e0dc";
      "fg+" = "#cdd6f4";
      prompt = "#cba6f7";
      "hl+" = "#f38ba8";
    };
  };

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    historySubstringSearch.enable = true;
    defaultKeymap = "emacs";
    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
    ];
    history = {
      ignoreAllDups = true;
      save = 100000;
      size = 100000;
    };
    shellAliases = {
      cat = "bat"; # TODO: make bat a dependency
      ta = "tmux attach -t";
      tl = "tmux list-sessions";
      ts = "tmux new-session -s";
      tt = "tmux a -t $(tmux list-sessions -F '#S' | fzf --height 10%)";
      postingcdf = "posting -c ~/.local/share/posting/cognite -e ~/.local/share/posting/cognite/.env";
    };
    initContent = ''
      # k9s misrenders background colors under the tmux-256color terminfo
      # entry (https://github.com/derailed/k9s/issues/3722); xterm-256color
      # doesn't have the bug, so force it only when actually inside tmux.
      if [[ -n "$TMUX" ]]; then
        alias k9s='TERM=xterm-256color k9s'
      fi

      # move forward and backward by smaller jumps
      export WORDCHARS='''

      # set current working directory as title
      precmd () {print -Pn "\e]0;%~\a"}
    '';
  };
}
