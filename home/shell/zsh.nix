{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "emacs";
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
    };
    initContent = ''
      # move forward and backward by smaller jumps
      export WORDCHARS='''

      # set current working directory as title
      precmd () {print -Pn "\e]0;%~\a"}

      # FZF
      if command -v fzf-share >/dev/null; then
        source "$(fzf-share)/key-bindings.zsh"
        source "$(fzf-share)/completion.zsh"
      fi

      export FZF_DEFAULT_OPTS=" \
      --info=inline --border=sharp --margin=1 \
      --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
      --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
      --color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
      --preview-window=border-sharp"
    '';
  };
}
