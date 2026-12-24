# dotfiles

Files that declare my computing environments.

To have a pleasant experience while editing the Nix files, run the following command to have the Nix formatter and LSP available in your path:

```bash
nix develop -c zsh
```

# hosts
This configuration manages the following machines:

- carina: My main laptop, a ThinkPad P14s Gen 5.

- whirlpool: My remote server hosted on DigitalOcean.

## droplets
I host my personal website and some self-hosted services on DigitalOcean droplets. Currently, DigitalOcean doesn't support NixOS as a native image option, so we have no choice but to build a custom image and use it in our droplet.

To build a qcow2 file for uploading to DigitalOcean, build the image with:

```bash
nix build .#whirlpoolImage
# equivalently:
nixos-rebuild build-image --image-variant digital-ocean --flake .#whirlpool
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
 - [ ] Deploy whirlpool with [deploy-rs](https://github.com/serokell/deploy-rs) instead of `nixos-rebuild --target-host` + `doctl | awk`: add the input, a `deploy.nodes.whirlpool` entry (`user = "root"`, `remoteBuild = true` so the Mac can deploy), and `deployChecks` in `checks`. First push the `git+file://` site inputs (www, zaventro-com, quieres-fumar) to a forge, so deploys don't depend on carina's local checkouts


## Known Issues:
 - [ ] Need to update hyprpaper (0.6.0 -> 0.7.0) as the socket location has moved
