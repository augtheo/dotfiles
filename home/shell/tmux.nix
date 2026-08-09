{ pkgs, ... }:

{
  programs.tmux = {
    enable = true;
    mouse = true;
    shell = "${pkgs.zsh}/bin/zsh";
    escapeTime = 0;
    extraConfig = # bash
      ''
        set -g status-position top
        set -g renumber-windows on
        set -g status-left-length 200
        set -g status-right-length 200

        bind r source-file ~/.config/tmux/tmux.conf \; display "reloaded"


        # open in current path by default
        unbind '"'
        unbind '%'

        bind  c  new-window      -c "#{pane_current_path}"
        bind  s  split-window -v -c "#{pane_current_path}"
        bind  v  split-window -h -c "#{pane_current_path}"

        bind -n M-g if-shell -F '#{==:#{session_name},scratch}' {
          detach-client
        } {
          display-popup -E "tmux new-session -A -s scratch"
        }

        bind -n M-p display-popup -E -w 80% -h 70% -b rounded -T " workspaces " "gwn"

        bind -n M-d display-popup -E -w 90% -h 85% -b rounded -T " gh-dash " "gh-dash"

        # pane navigation
        bind -r h select-pane -L  # move left
        bind -r j select-pane -D  # move down
        bind -r k select-pane -U  # move up
        bind -r l select-pane -R  # move right

        # last window / last session
        bind \; last-window
        bind L switch-client -l

        # window navigation
        bind -r n next-window
        bind -r p previous-window
        bind ^ last-window
      '';
    terminal = "tmux-256color";
    plugins = with pkgs; [
      {
        plugin = tmuxPlugins.catppuccin;
        extraConfig = # tmux
          ''
            set -gq allow-passthrough all

            set -g @catppuccin_window_right_separator "█ "
            set -g @catppuccin_window_number_position "right"
            set -g @catppuccin_window_middle_separator " █"

            set -g @catppuccin_window_default_fill "number"
            set -g @catppuccin_window_current_fill "number"

            # Show the window name (set by gwn, e.g. "Files Changed") rather
            # than the live pane title, which follows whatever the
            # foreground program sets (Claude's chat summary, hunk's diff
            # target, etc).
            set -g @catppuccin_window_text " #W"
            set -g @catppuccin_window_current_text " #W"

            set -g @catppuccin_status_modules_right "application session host"
            set -g @catppuccin_status_fill "all"
            set -g @catppuccin_status_left_separator "null"
            set -g @catppuccin_status_right_separator " "

            set -g @catppuccin_date_time_icon "null"
            set -g @catppuccin_application_icon "null"
            set -g @catppuccin_host_icon "null"
            set -g @catppuccin_user_icon "null"
            set -g @catppuccin_session_icon "null"
            set -g @catppuccin_date_time_text "%Y-%m-%d %H:%M"
          '';
      }
    ];
  };
}
