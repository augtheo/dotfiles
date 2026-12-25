{
  config,
  lib,
  user,
  ...
}:

let
  kittyApp = "${
    config.home-manager.users.${user.name}.programs.kitty.package
  }/Applications/kitty.app";
  # Option sits where Super does on a PC keyboard. Ctrl would clobber ctrl-c / ctrl-hjkl in terminals.
  mod = "alt";
  wsMod = "ctrl";

  workspaces = map toString (lib.range 1 9);
  forWorkspaces = f: lib.listToAttrs (map f workspaces);
in
{
  system.primaryUser = "augustine.theodore@cognitedata.com";

  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToControl = true;
  };

  system.defaults = {
    spaces.spans-displays = true;
    dock.expose-group-apps = true;
  };

  services.aerospace = {
    enable = true;
    settings = {
      enable-normalization-flatten-containers = true;
      enable-normalization-opposite-orientation-for-nested-containers = true;
      on-focused-monitor-changed = [ "move-mouse monitor-lazy-center" ];

      gaps = {
        inner.horizontal = 4;
        inner.vertical = 4;
        outer.left = 8;
        outer.right = 8;
        outer.top = 8;
        outer.bottom = 8;
      };

      mode.main.binding = {
        "${mod}-enter" = "exec-and-forget open -na ${kittyApp}";
        "${mod}-c" = "close";
        "${mod}-f" = "fullscreen";
        "${mod}-shift-r" = "reload-config";

        "${mod}-h" = "focus left";
        "${mod}-j" = "focus down";
        "${mod}-k" = "focus up";
        "${mod}-l" = "focus right";

        "${mod}-shift-h" = "move left";
        "${mod}-shift-j" = "move down";
        "${mod}-shift-k" = "move up";
        "${mod}-shift-l" = "move right";

        "${mod}-tab" = "workspace-back-and-forth";
        "${mod}-shift-space" = "layout floating tiling";
      }
      // forWorkspaces (n: {
        name = "${wsMod}-${n}";
        value = "workspace ${n}";
      })
      // forWorkspaces (n: {
        name = "${wsMod}-shift-${n}";
        value = "move-node-to-workspace --focus-follows-window ${n}";
      });

      # kitty has no routing rule so mod-enter still opens it on the current workspace;
      # it lands on 1 at startup because that's the initially focused workspace.
      after-startup-command = [
        "exec-and-forget open -a ${kittyApp}"
        "exec-and-forget open -na 'Google Chrome' --args --profile-directory=Default"
        "exec-and-forget open -a Slack"
        "exec-and-forget open -a Spotify"
      ];

      on-window-detected = [
        {
          "if".window-title-regex-substring = "Picture-in-Picture";
          run = "layout floating";
        }
        {
          "if".app-id = "com.google.Chrome";
          run = "move-node-to-workspace 2";
        }
        {
          "if".app-id = "com.tinyspeck.slackmacgap";
          run = "move-node-to-workspace 3";
        }
        {
          "if".app-id = "com.spotify.client";
          run = "move-node-to-workspace 9";
        }
      ];
    };
  };
}
