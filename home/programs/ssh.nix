{
  programs.ssh = {
    enable = true;
    # https://github.com/FiloSottile/whoami.filippo.io?tab=readme-ov-file#how-do-i-stop-it
    # matchBlocks."*" = {
    #   pubkeyAuthentication = "no"; # Maps to PubkeyAuthentication no
    #   identitiesOnly = true; # Maps to IdentitiesOnly yes
    # };
  };
}
