# system/

Everything Home Manager cannot own: the pacman package set, the `/etc` files
that differ from a stock install, the enabled systemd units, and the runtime
patches applied to a Noctalia plugin and to Niri's gesture distances.

`../bootstrap.sh` applies all of it, idempotently, on a fresh machine.

| Path | What it is |
|---|---|
| `pkglist.txt` | The 269 packages from `pacman -Qeq`, grouped. Applied with `sudo pacman -S --needed - < system/pkglist.txt`. |
| `etc/` | `/etc` files that are not distro defaults, mirrored at the same relative path. |
| `services.txt` | systemd units to `enable --now`, as `<system\|user> <unit>`. |
| `noctalia/screen-toolkit.patch` | Panel layout patch for the Screen Toolkit plugin. |
| `apply-screen-toolkit-patch.sh` | Applies that patch to Noctalia's materialized plugin copy. |
| `niri/gesture-sensitivity.patch` | Halves the three-finger touchpad swipe distances in niri 26.04. |
| `build-niri-patched.sh` | Builds the patched niri into `~/.local/opt/niri-patched/`. |

## Why a package list instead of Ansible

Ansible earns its keep across many hosts or mixed distributions. Here there is
one Arch machine: `pacman -T` already tells us what is missing, `--needed` is
already idempotent, `install -D` is already idempotent, and `systemctl enable`
is already idempotent. A 100-line script that reuses those gives the same
result without a Python runtime, an inventory, or a YAML layer.

## What is covered

- **Packages.** `pkglist.txt` is generated from `pacman -Qeq`, so it is exactly
  the explicitly installed set — not the 848 dependency packages, which pacman
  resolves on its own.
- **System config.** `/etc/greetd/config.toml` (the `noctalia-greeter-session`
  login), `/etc/systemd/zram-generator.conf` (zram = ram/2, zstd),
  `/etc/systemd/system/disable-pbtn-wake.service` (the power button must not
  wake this laptop from suspend), `/etc/systemd/system/s2idle-sleep.service`
  (s2idle instead of S3: with no battery fitted the firmware leaves S3 on its
  own within seconds), and `/etc/pacman.conf` (the `endeavouros` and
  `warpdotdev` repositories).
- **Services.** `services.txt`, including the user-level `ydotool.service`.
- **User config and CLI tools.** `../install.sh` + Home Manager, including
  `luciole` and its EGL fix from the flake.
- **Shell plugins.** The zsh plugins and powerlevel10k are Home Manager
  symlinks into the Nix store, pinned by `flake.lock`.
- **The screen-toolkit panel size.** Via the patch script.
- **The three-finger gesture distance.** Via the patched niri binary and the
  `niri.service` user drop-in.

## What is not covered

- **Runtime state.** Noctalia palettes, plugin data, herdr sessions, Neovim's
  lazy.nvim plugins (restored from `lazy-lock.json` on first start), and
  Noctalia's own generated theme files. Recreated by using the machine.
- **Other repositories.** `~/.config/opencode`, `~/.hermes` (the
  `hermes-gateway` user unit), SSH/GPG keys, and browser profiles.
- **Machine-specific identity.** Hostname, `/etc/locale.conf`,
  `/etc/vconsole.conf`, the pacman mirrorlist, and disk layout.
- **The `greeter` user.** Created by the `greetd` package's sysusers file, so
  no manual step is needed.

## The EndeavourOS repository caveat

`pkglist.txt` contains `endeavouros-*` and `eos-*` packages, and
`warpdotdev` for `cloudflare-warp-bin`. Both repositories are declared in
`etc/pacman.conf`, but their mirrorlists are not in this repo:

- `/etc/pacman.d/endeavouros-mirrorlist` comes from `endeavouros-mirrorlist`,
  which lives in the repo it enables — bootstrap it the way the EndeavourOS
  ISO does, or drop those packages from `pkglist.txt` on plain Arch.
- `[warpdotdev]` has an inline `Server`, so it needs nothing extra.

`bootstrap.sh` retries package by package when the batch fails and prints what
it could not install, so a missing repository degrades instead of aborting.

## The screen-toolkit patch

The panel width is host-owned: Noctalia copies the plugin into
`~/.local/state/noctalia/plugins/materialized/` and reads `plugin.toml` from
there, so editing the community source does nothing. The patch changes only
layout numbers:

| | Upstream | Here |
|---|---|---|
| Panel width | 380 | 520 |
| Tile | 30 px, radius 9 | 44 px, radius 14 |
| Glyph | 16 px | 24 px |
| Label | 11 px, max 100 | 12 px, max 120 |

`auto_update` is `"none"` in `~/.config/noctalia/config.toml`, so the plugin
does not update itself. If you reinstall or update it, materialization
overwrites the patch — re-run `system/apply-screen-toolkit-patch.sh`.

## The niri gesture patch

Niri 26.04 hardcodes the touchpad swipe distances, so a config change cannot
make three-finger gestures lighter. `system/niri/gesture-sensitivity.patch`
halves both constants:

| Gesture | Upstream | Here |
|---|---|---|
| Horizontal swipe (columns / tabs) | 1200 | 600 |
| Vertical swipe (workspaces) | 300 | 150 |

`system/build-niri-patched.sh` downloads niri v26.04, applies the patch, builds
it into `~/.local/opt/niri-patched/niri`, and records a stamp keyed on the patch
hash (subsequent runs are a no-op). The tracked drop-in
`.config/systemd/user/niri.service.d/10-patched-gestures.conf` runs that binary
for `niri.service`; log out and back in to pick it up. The pacman `niri`
package stays installed for `niri-session`, resources, and `niri msg`.
