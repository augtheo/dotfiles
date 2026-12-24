{ pkgs, user, ... }:
{
  time.timeZone = "Asia/Kolkata";

  programs.zsh.enable = true;

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep-since 14d --keep 5";
    };
  };

  users.mutableUsers = false;
  users.users.${user.name} = {
    isNormalUser = true;
    description = user.fullName;
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "cgit"
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = user.sshKeys;
  };
}
