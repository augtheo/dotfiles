# dotfiles

Files that declare my computing environments.

To have a pleasant experience while editing the nix files run the following to have the nix formatter and lsp available in your path.

```bash
nix develop -c zsh
```


## droplets
I host my personal website and some selfhosted services on digitalocean droplets. Currently digitalocean doesn't support NixOs as a native image option. So we have no way but to build a custom image and use it in our droplet. 

To build a qcow2 file for uploading to digitalocean, build the image with :

```bash
nix build .#nixosConfigurations.whirlpool.config.formats.do
```

To remotely update the configuration

```bash
nixos-rebuild switch --flake .#whirlpool --target-host root@$(doctl compute droplet list | awk '$2 == "whirlpool" {print $3}')
```

## TODO: 
 - [ ] Fix unicode in emacs gui
 - [ ] Create a devshell repository for my commonly used dev environments
 - [ ] Use nix secrets management
 - [ ] Use separate SSH keys for connecting to different machines [SSH client sends all your public keys to a remote server by default](https://github.com/FiloSottile/whoami.filippo.io?tab=readme-ov-file#how-do-i-stop-it)

