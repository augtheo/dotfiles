{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    defaultKeymap = "emacs";
    initExtra = ''
      # FZF
      if command -v fzf-share >/dev/null; then
        source "$(fzf-share)/key-bindings.zsh"
        source "$(fzf-share)/completion.zsh"
      fi

      fmpc() {
        local song_position
        song_position=$(mpc -f "%position%) %artist% - %title%" playlist | \
          fzf-tmux --query="$1" --reverse --select-1 --exit-0 | \
          sed -n 's/^\([0-9]\+\)).*/\1/p') || return 1
        [ -n "$song_position" ] && mpc -q play $song_position
      }


      export FZF_DEFAULT_OPTS=" \
      --info=inline --border=sharp --margin=1 \
      --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
      --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
      --color=marker:#f5e0dc,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
      --preview-window=border-sharp"
    '';
  };
}
