{ pkgs, ... }: {
  programs.mpv = {
    enable = true;
    bindings = { };
    config = {
      fullscreen = "yes";
      osc = "no";
      gpu-context = "wayland";
      vo = "gpu";
      cache = "yes"; # TODO: Create a separate profile for big-cache
      demuxer-thread = "yes";
      demuxer-max-bytes = "512MiB";
      demuxer-readahead-secs = "480";
    };
    defaultProfiles = [ "gpu-hq" ];
    scripts = [
      pkgs.mpvScripts.uosc
      pkgs.mpvScripts.mpv-notify-send
      pkgs.mpvScripts.thumbfast
    ];
  };
}
