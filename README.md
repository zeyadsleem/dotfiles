# dotfiles

Personal dotfiles and Home Manager setup, managed declaratively with
[Nix](https://nixos.org) flakes on top of an Arch (EndeavourOS) base.

Everything lives in one repo: shell, editor, terminal, compositor, desktop
shell and app configs, plus user scripts. Home Manager owns the dots; the only
paths it does not manage (the `~/.local/bin` script directory and the tracked
`.desktop` files) are linked by `install.sh`.

The desktop is **Niri + Noctalia**: Niri manages windows, Noctalia owns the
bar, launcher, notifications, OSD, clipboard, wallpaper, lock screen and
session actions. Terminal agents run under **Herdr**, whose Noctalia plugin
shows agent state in the bar.

## Quick reference

| What you want | Do this |
|---|---|
| Add a CLI package | edit `nix/modules/packages.nix`, then re-switch |
| Remove a package | delete its line, then re-switch |
| Edit a config file | edit the live repo file (e.g. `~/.config/niri/config.kdl`), it applies on next load |
| Apply changes | `~/dotfiles/install.sh` (or the `nix run` command below) |
| Undo a broken change | `home-manager switch --rollback` |
| Open apps | `Mod+D` (Noctalia launcher) or the bar icon |
| Switch keyboard layout | `Mod+Space` (US ⇄ Arabic) |
| Control center | `Mod+S` |
| Noctalia settings | `Mod+Shift+Comma` |
| Change wallpaper | `wp`, or Noctalia control center → Wallpaper |
| Lock the screen | `Super+Alt+L` |
| Power menu | `Mod+Shift+E` |
| Notifications | `Mod+Shift+N` (control center, notifications tab) |
| Clipboard history | `Mod+C` |
| Phone panel (KDE Connect) | `Mod+Alt+K` |
| Send files (LocalSend) | `Mod+Alt+L` |
| Pomodoro timer | click the brain icon in the bar (right click starts/pauses) |
| Window switcher | hold `Alt+Tab` (reverse: `Alt+Shift+Tab`) |
| Terminal sessions | `herdr`, or `hs` / `hc` for the shell/code sessions |

Noctalia reads `~/.config/noctalia/config.toml`. Changes made in its GUI or
through `noctalia msg` are written to `~/.local/state/noctalia/settings.toml`
and override the repo config — check that file when a change does not stick.

Arabic launcher search (e.g. `كروم`, `متصفح`, `تليجرام`, `حاسبة`) comes from
`~/.local/bin/noctalia-arabic-aliases`, which `install.sh` runs after the
switch. It adds `Name[ar]`/alias fields to desktop entries in
`~/.local/share/applications` while keeping the UI in English. Edit the
mapping in the script and re-run it after installing apps.

### Login

The greeter is **Noctalia Greeter** running on [greetd](https://docs.noctalia.dev/greeter/),
not SDDM. greetd launches `noctalia-greeter-session`, which brings up its own
wlroots compositor and draws the login screen. Niri starts only after
authentication, so there is no unlocked window at boot.

- `/etc/greetd/config.toml` sets `command = "/usr/bin/noctalia-greeter-session"`
  and `user = "greeter"`. It is tracked in `system/etc/`.
- The unit is pinned to that file with a drop-in
  (`/etc/systemd/system/greetd.service.d/10-config.conf` →
  `ExecStart=/usr/bin/greetd -c /etc/greetd/config.toml`), also tracked in
  `system/etc/`. Without it this
  machine's greetd read the stale `/etc/greetd/greetd.conf` (which launched
  `sway`), so the greeter exited and the boot ended on a black screen.
- Exactly one display manager: `sddm.service` disabled, `greetd.service` enabled.
- Appearance sync lives in Noctalia → Settings → Security → Noctalia Greeter.
  For prompt-free sync: `sudo noctalia-greeter passwordless-sync enable zeyad`.

If the greeter ever fails to start, switch to a TTY and restore SDDM:

```bash
sudo systemctl disable --now greetd
sudo systemctl enable --now sddm
```

## How it's organized

```
~/dotfiles
├── flake.nix            # root flake — inputs + homeConfigurations."zeyad"
├── flake.lock
├── install.sh           # dotfiles + Home Manager only
├── bootstrap.sh         # fresh machine: packages, /etc, services, then install.sh
├── system/              # everything Home Manager cannot own
│   ├── pkglist.txt      # the explicit pacman set (pacman -Qeq)
│   ├── services.txt     # systemd units to enable
│   ├── firewall.conf    # firewalld services/ports for the default zone
│   ├── etc/             # /etc files that are not distro defaults
│   └── noctalia/        # screen-toolkit panel patch + apply script
├── .envrc               # `use flake` for direnv
├── nix/
│   ├── home.nix         # imports the modules below
│   └── modules/         # one concern each:
│       ├── packages.nix # home.packages — the CLI tool set
│       ├── kdeconnect.nix # KDE Connect daemon + phone sync
│       ├── git.nix      # programs.git
│       ├── zsh.nix      # links ~/.zshrc and ~/.p10k.zsh
│       ├── kitty.nix    # links ~/.config/kitty
│       ├── konsole.nix  # Konsole wrapper (no menubar/tabbar/toolbars)
│       ├── yazi.nix     # links ~/.config/yazi
│       └── dotfiles.nix # Level 2 configs (nvim, niri, noctalia, apps)
├── .config/             # the actual configs (source of truth)
└── .local/bin/          # user scripts
```

## Activating / applying changes

```bash
cd ~/dotfiles
nix run .#home-manager -- switch --flake '.#zeyad'
```

or:

```bash
~/dotfiles/install.sh
```

Each switch creates a **generation** you can roll back to.

## Fresh machine

`install.sh` restores the dots and the user-level packages; it knows nothing
about the 269 pacman packages, `/etc`, or systemd units. `bootstrap.sh` covers
those, in order, and is idempotent:

```bash
# 1. Arch or EndeavourOS, with the endeavouros + warpdotdev repos in pacman.conf
# 2. Nix (Determinate installer):
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
# 3. everything else:
~/dotfiles/bootstrap.sh
```

What each step does:

1. `pacman -T` against `system/pkglist.txt`, then installs only what is
   missing (`--needed`, so re-runs are no-ops). A batch failure is retried
   package by package so one unavailable package cannot abort the run.
2. Copies `system/etc/*` into `/etc` — only files that differ from the
   destination (`cmp -s`), so local edits are never silently clobbered.
3. `systemctl enable --now` every unit in `system/services.txt`, system and
   user scope.
4. Adds the firewalld services/ports from `system/firewall.conf` to the default
   zone (KDE Connect, Syncthing, LocalSend) and reloads firewalld.
5. Runs `install.sh` (Nix + Home Manager + zsh plugins + Herdr integration).
6. Applies the Screen Toolkit panel patch to Noctalia's materialized plugin.

See `system/README.md` for what is deliberately not covered (runtime state,
keys, browser profiles, the EndeavourOS mirrorlist bootstrap).

## Three-layer model

1. **Level 1 — fully Nix**: CLI tools in `home.packages` (`git`, `neovim`,
   `ripgrep`, `fd`, `zoxide`, `eza`, `bat`, `lazygit`, `delta`, `jq`, `yq`,
   `htop`, `btop`, `tree`, `unzip`) plus the git config via `programs.git`.
2. **Level 2 — config only**: the *configs* for Niri, Noctalia, kanshi,
   gtk-3.0 and the apps are managed by Home Manager, but the **binaries stay
   from pacman** (safer for fast-moving/GPU-tied software like the compositor).
   The pacman set itself is tracked in `system/pkglist.txt`.
3. **Level 3 — untouched**: kernel/GPU drivers/systemd stay system-managed;
   zsh/fzf stay on pacman because `~/.zshrc` sources `/usr/share/...` paths
   that a Nix-provided binary would break. Powerlevel10k is cloned to
   `~/powerlevel10k`, and the zsh plugins are cloned into
   `~/.local/share/zinit/plugins` (the zinit *layout* is reused, the zinit
   loader is not). The zsh config itself lives in a single `~/.zshrc`
   (aliases/functions included), with `~/.p10k.zsh` kept separate as the
   generated Powerlevel10k config.

## How the dots get to ~

There are three deliberately separate paths:

1. **Home Manager (declarative).** `home.file` entries point **out-of-store** at
   the live repo (`$HOME/dotfiles`) via `mkOutOfStoreSymlink`. That is
   deliberate: Noctalia writes generated theme files at runtime (GTK CSS, Kitty
   palette, palettes under `~/.config/noctalia/`), so the targets must not be
   frozen read-only into the store. Directories that hold runtime state (niri,
   noctalia, herdr, konsole) are linked per-file; clean directories
   (nvim, yazi, kitty, kanshi, ripgrep) are linked whole.
2. **`install.sh` bootstrap links.** Two paths are not Home Manager's: the whole
   `~/.local/bin` directory (so every script in the repo is on `PATH`) and the
   tracked `.desktop` files in `~/.local/share/applications`. `install.sh`
   creates/refreshes them idempotently before the switch. `~/.local/bin` must be
   linked first: Home Manager writes the `konsole` wrapper through it into the
   repo.
3. **Runtime-generated.** Noctalia writes `~/.config/niri/noctalia.kdl`,
   `~/.config/kitty/themes/noctalia.conf`, the Yazi theme and the Konsole
   colorscheme. Those are ignored by git and never declared as `home.file`.

The repo location is computed, not hard-coded:

```nix
_module.args.dotfilesDir = config.home.homeDirectory + "/dotfiles";
```

Using `./.` would copy the repo into the store during evaluation and all those
symlinks would point at a read-only snapshot. `.envrc` runs `use flake` against
the `devShells.default` output (nil, nixfmt, statix).

## Herdr

Herdr is the terminal/agent runtime that replaced tmux and workmux:

```bash
herdr                     # TUI
herdr session attach      # attach to a session
hs                        # attach to the "shell" session
hc                        # attach to the "code" session
herdr machine list        # configured machines
```

The Noctalia plugin `hy4ri/herdr` (v1.2.1, plugin API 43) adds a bar widget
and panel. On Niri it focuses an existing terminal window instead of opening a
duplicate; this needs `NIRI_SOCKET` in Noctalia's environment (it inherits it
from the Niri session) and the `niri` + `ps` tools.

`install.sh` runs `herdr integration install opencode` once. Those files land
in `~/.config/opencode` (a separate repo) and are runtime state, not dotfiles.

## Pomodoro timer

The bar carries **Pomodoro Heatmap** (`adam-gassem/pomodoro-heatmap`): a brain
icon with the live countdown, plus a panel with a focus heatmap, streaks and
stats. Settings live in `config.toml` under
`[plugin_settings."adam-gassem/pomodoro-heatmap"]` — 25/5/15 with four rounds,
breaks auto-start, focus sessions wait for a click, soft-chime + notification,
120-minute daily goal.

- Left click: panel; right click: start/pause; middle click: skip; scroll: ±1 min.
- Script it with `noctalia msg plugin adam-gassem/pomodoro-heatmap:engine all <event>`
  (`start`, `pause`, `toggle`, `skip`, `finish`, `reset`, `stop`).
- On a fresh machine install it from **Settings → Plugins → Pomodoro Heatmap**.
  The plugin itself is runtime state under `~/.local/state/noctalia/plugins`.

## Shell AI helpers

- `gpt <question>` — `opencode run` on the free `opencode/big-pickle` model.
  `-c` continues the last session, `-m provider/model` overrides the model.
- `img <prompt>` — free image generation through the pollinations.ai endpoint
  `tgpt` uses, no API key; saves to `~/Pictures/ai` and opens the result.

## Notes / pitfalls already hit

- **No `executable = true` on out-of-store script links.** Home Manager builds
  `executable = true` files with `cp`, which dereferences the symlink to the
  live-repo path *outside* the Nix sandbox and fails the build. The repo scripts
  are already `+x`, so plain symlinks preserve executability.
- **One path, one manager.** Don't declare `.config/lazygit` as a whole
  directory in one module *and* `.config/lazygit/config.yml` per-file in
  another — Home Manager errors with `Error installing file ... outside $HOME`.
  Link each path exactly once.
- **Keep fzf/zsh on pacman** — `~/.zshrc` sources
  `/usr/share/fzf/key-bindings.zsh` and `/usr/share/zsh/site-functions`, which
  only exist from the Arch packages.
- **Noctalia needs `libjxl 0.12`.** Installing `noctalia` without a full
  `pacman -Syu` leaves the old `libjxl` and the binary fails with
  `libjxl_threads.so.0.12: cannot open shared object file`. On this machine
  `libjxl` is pinned in `/etc/pacman.conf` (`IgnorePkg = libjxl libvdpau`),
  so `pacman -Syu` skips it. Until that line is removed, a wrapper at
  `~/.local/bin/noctalia` runs `/usr/bin/noctalia` against a user-local copy
  of the library in `~/.local/lib/noctalia-libjxl`. Fix it permanently with:

  ```bash
  sudo sed -i 's/^IgnorePkg.*/#&/' /etc/pacman.conf
  sudo pacman -Syu
  ```

  Once `/usr/lib/libjxl_threads.so.0.12` exists the wrapper is a passthrough.
- **Noctalia template writes.** The Kitty template skips an existing
  `kitty.conf`; the repo config includes `themes/*.conf` explicitly so the
  generated palette is still loaded.
- **One palette file, three terminals.** `~/.config/kitty/themes/noctalia.conf`
  is the palette source. The Konsole and Yazi hooks parse it, so Kitty stays
  installed even though Konsole is the default terminal.

## Reference

- Noctalia: <https://noctalia.dev> — Niri integration:
  <https://docs.noctalia.dev/noctalia/compositor-settings/niri/>
- Herdr: <https://herdr.dev> — Noctalia plugin:
  <https://noctalia.dev/plugins/community/herdr>
- Migration design: `docs/superpowers/specs/2026-11-05-noctalia-migration-design.md`
- Earlier design: `docs/superpowers/specs/2026-08-28-nix-home-manager-migration-design.md`
