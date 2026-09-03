# AGENTS.md

## Quick start

```bash
# Dev shell (provides nil, nixfmt-classic, bash-language-server)
nix develop -c zsh

# Format all Nix files
nix fmt

# Build a specific host (dry run)
nix build .#nixosConfigurations.carina.config.system.build.toplevel
```

## Hosts

| Hostname | Type | Arch | User in home-manager |
|---|---|---|---|
| `carina` | NixOS | x86_64-linux | `users.augtheo` |
| `whirlpool` | NixOS | x86_64-linux | `users.augtheo` |
| `cassiopeia` | nix-darwin | aarch64-darwin | `users."augustine.theodore@cognitedata.com"` |

cassiopeia uses `backupFileExtension = "bak"` in home-manager; the others do not.

## Apply changes

- **NixOS laptop (carina):** `sudo nixos-rebuild switch --flake .#carina`
- **macOS (cassiopeia):** `darwin-rebuild switch --flake .#cassiopeia`
- **Remote server (whirlpool):** `nixos-rebuild switch --flake .#whirlpool --target-host root@$(doctl compute droplet list | awk '$2 == "whirlpool" {print $3}')`
- **DO image:** `nix build .#whirlpoolImage` (produces qcow2 for DigitalOcean)

## Repo structure

- `flake.nix` — single entrypoint; all host configs are defined here via `mkHost`.
- `hosts/<name>/` — per-host system-level config (`configuration.nix`, `hardware-configuration.nix`, `disk-config.nix` for carina, `sops.nix`).
- `hosts/<name>/home.nix` + `home-manager.nix` — per-host home-manager imports.
- `hosts/common/` — shared NixOS modules (`user/augtheo.nix`).
- `home/` — reusable home-manager modules (shell, wayland, programs, scripts, services).
- `themes/` — theme module: `palette.json` (vendored Catppuccin data), `default.nix` (`mkTheme` factory + `hyprland`/`css`/`vicinae`/`palette` adapters), `<flavor>.nix` preset entrypoints. Imported as data (not a NixOS module); new files must be `git add`-ed before nix can see them.
- `wallpapers/` — wallpaper images consumed directly by home-manager (`desktop.jpg` for hyprpaper, `lock.jpg` for hyprlock). New files must be `git add`-ed before nix can see them.
- `system/options.nix` — legacy shared options (only used by whirlpool now; carina and cassiopeia have their own `hosts/<name>/options.nix`).
- `.config/rofi/` and `.config/ncmpcpp/` — static files symlinked via `home.file`.
- `secrets/` — per-host SOPS/age-encrypted secret files (keys in `.sops.yaml`).

## Notable quirks

- **No CI, no tests, no pre-commit hooks in this repo.**
- **`themes/<flavor>.nix` is a callable preset, not a NixOS module.** `(import ./themes/mocha.nix) { }` returns adapter projections (`hyprland`, `css`, `vicinae`, `palette`) plus `accent`/`flavor`. Default accents: latte → maroon, others → mauve. Consumer style/config strings interpolate `theme.css` roles (`accent`, `bg`, `border`, `surface`, `text`, `muted`, `danger`) — never hardcode hex.
- **Waybar CSS is embedded** inside `home/wayland/waybar.nix` as a string, not a separate file.
- **Rofi scripts are dynamic** — `home/scripts/rofi.nix` builds `rofiWallpaper` and `rofiScreenshot` via `pkgs.writeShellScriptBin`. The app launcher, clipboard, and power menu all live in vicinae (`vicinae://open`, `vicinae://extensions/vicinae/clipboard/history`, `vicinae://extensions/vicinae/power`), not rofi.
- **Wayland modules (`home/wayland/`) only imported on carina.** Not included on cassiopeia (mac) or whirlpool (server).
- **Overlays differ per host:** carina gets `firefox-nightly-bin.overlay` + `opencode-flake.overlays.default`; cassiopeia gets `nixpkgs-firefox-darwin.overlay` + `claude-code.overlays.default` + `opencode-flake.overlays.default`.
- **`cassiopeia/options.nix` exists but is unused** — its `home.nix` defines `userName` locally instead of importing it.
- **Unfree packages** are allowlisted in `flake.nix` via `allowUnfreeList` and also redundantly in each host's `configuration.nix`.

## Git conventions

Commit messages loosely use `feat:`, `fix:`, `refactor:` prefixes but not consistently. No conventional commits enforcement.

## Secrets

`sops-nix` is wired per-host. Each host has its own `sops.nix` pointing at `secrets/<host>.yaml`.
Edit: `sops secrets/carina.yaml` (must have the admin `augtheo` key available locally).
Add a new host: generate an age key on the machine, add it to `.sops.yaml`, create `secrets/<host>.yaml`, and write `hosts/<host>/sops.nix`.
