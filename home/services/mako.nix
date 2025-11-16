{ config, pkgs, ... }: {
  services = {
    mako = {
      enable = false;
      settings = {
        font = "JetBrainsMono Nerd Font 12"; # TODO : Isolate config
        padding = "15";
        default-timeout = 5000;
        border-size = 2;
        background-color = "#1e1e2e";
        border-color = "#b4befe";
        progress-color = "over #313244";
        text-color = "#cdd6f4";
        icons = true;
        actions = true;
      };
      extraConfig = ''
          text-alignment=center
          [urgency=high]
          default-timeout=100000000
          border-color=#fab387
      '';
    };
  };
}
