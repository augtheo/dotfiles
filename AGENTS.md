# AGENTS.md

## Quick start

```bash
# Dev shell (provides nil, nh, treefmt, bash-language-server)
nix develop -c zsh

# Format + lint (nixfmt, deadnix, statix, shellcheck via treefmt-nix; config in treefmt.nix)
nix fmt

# Checks: formatting + theme interface assertions
nix flake check

# Build a host without switching
nh os build .        # or: nh darwin build .
```

## Hosts

| Hostname | Type | Home profile |
|---|---|---|
| `carina` | NixOS laptop | `desktop` |
| `nebula` | NixOS laptop (placeholder hardware config) | `desktop` |
| `whirlpool` | NixOS server (DigitalOcean) | `base` |
| `cassiopeia` | nix-darwin | `workstation` |

The username is the `userName` argument to `mkHost` (default `augtheo`; cassiopeia overrides it).

## Apply changes

- **NixOS (carina, nebula):** `nh os switch` (or `sudo nixos-rebuild switch --flake .#<host>`)
- **macOS (cassiopeia):** `nh darwin switch` (or `sudo darwin-rebuild switch --flake .#cassiopeia`)
- **Remote server (whirlpool):** `nixos-rebuild switch --flake .#whirlpool --target-host root@$(doctl compute droplet list | awk '$2 == "whirlpool" {print $3}')`
- **DO image:** `nix build .#whirlpoolImage` or `nixos-rebuild build-image --image-variant digital-ocean --flake .#whirlpool` (gzipped qcow2; nixpkgs' built-in image support, no nixos-generators)

## Repo structure

- `flake.nix` — single entrypoint. `mkHost` wires every host: picks NixOS vs nix-darwin from `system`, imports `modules/common` + `modules/<platform>`, home-manager, catppuccin, and `hosts/<name>/{configuration,home}.nix`. It passes `inputs`, `user` and `theme` as specialArgs to system *and* home-manager modules.
- `modules/common/` — shared by NixOS + darwin (nix settings/cachix, catppuccin flavor/accent).
- `modules/nixos/` — `default.nix` (every NixOS host: user account, zsh, nh + GC), opt-in `desktop.nix`, `gaming.nix`, `sops.nix`.
- `modules/darwin/` — every darwin host (user account, nix.gc).
- `home/profiles/` — layered home-manager profiles: `base` (every host) ⊂ `workstation` (machines with a screen) ⊂ `desktop` (Linux/Hyprland). Host `home.nix` imports one profile and adds host-only bits.
- `home/` — reusable home-manager modules (shell, wayland, programs, services).
- `hosts/<name>/` — only host-specific config (hardware, disko, boot, sops secrets, display manager).
- `pkgs/by-name/<name>/` — local packages (shell scripts as `writeShellApplication` + `.sh`), auto-discovered and exposed via `overlays.default` (applied to every host) and `packages.<system>`.
- `themes/` — theme module: `palette.json` (vendored Catppuccin data), `default.nix` (`mkTheme` + `hyprland`/`css`/`vicinae`/`palette` adapters).
- `wallpapers/` — images consumed by hyprpaper/hyprlock/sddm.
- `secrets/` — per-host SOPS/age-encrypted secret files (keys in `.sops.yaml`).

New files must be `git add`-ed before nix can see them.

## Notable quirks

- **No CI or pre-commit hooks.** `nix flake check` is the test suite.
- **Theming has two paths, one source of truth.** The flavor/accent are set once per host in `mkHost` (default mocha/mauve). Apps with a Catppuccin port enable it next to the program (`catppuccin.kitty.enable = true;`); bespoke styling (hyprland, hyprlock, waybar, swaync, swayosd, vicinae, rofi, posting) reads the `theme` arg (`theme.css.accent`, `theme.hyprland`, …). Never hardcode hex or flavor names.
- **catppuccin input does not follow nixpkgs** — its ports build with its own toolchain and come from catppuccin.cachix.org.
- **Users:** reference `user.name` / `user.home` / `config.home.homeDirectory`, never a literal username or path.
- **Evaluating Linux hosts on the Mac:** textfox needs IFD on x86_64-linux, and whirlpool's site inputs are `git+file:///home/augtheo/...`, so full evals of those hosts only work on carina.
- **Waybar CSS is embedded** inside `home/wayland/waybar.nix` as a string.
- **Overlays differ per host** (`overlays` arg to `mkHost`); `self.overlays.default` is always applied.
- **Unfree packages** are allowlisted only in `flake.nix` (`allowUnfreeList`).

## Git conventions

Commit messages loosely use `feat:`, `fix:`, `refactor:` prefixes but not consistently. No conventional commits enforcement.

## Secrets

`sops-nix` is wired per-host. Each host has its own `sops.nix` pointing at `secrets/<host>.yaml`.
Edit: `sops secrets/carina.yaml` (must have the admin `augtheo` key available locally).
Add a new host: generate an age key on the machine, add it to `.sops.yaml`, create `secrets/<host>.yaml`, and write `hosts/<host>/sops.nix`.
