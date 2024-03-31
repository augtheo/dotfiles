{ pkgs }: {
  programs.tmux = {
    enable = true;
    extraConfig = ''
      set -g status-position top
    '';
    terminal = "tmux-256color";
    plugins = with pkgs; [{
      plugin = tmuxPlugins.catppuccin;
      extraConfig = ''
        set -gq allow-passthrough on

        set -g @catppuccin_window_right_separator "█ "
        set -g @catppuccin_window_number_position "right"
        set -g @catppuccin_window_middle_separator " █"

        set -g @catppuccin_window_default_fill "number"
        set -g @catppuccin_window_current_fill "number"

        set -g @catppuccin_status_modules_right "application session user host date_time"
        set -g @catppuccin_status_fill "all"
        set -g @catppuccin_status_left_separator " "
        set -g @catppuccin_status_right_separator " "

        set -g @catppuccin_date_time_icon "null"
        set -g @catppuccin_application_icon "null"
        set -g @catppuccin_user_icon "null"
        set -g @catppuccin_session_icon "null"
        set -g @catppuccin_date_time_text "%Y-%m-%d %H:%M"
      '';
    }];
  };
}
