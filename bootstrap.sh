#!/usr/bin/env bash
# Rebuild this machine from the repo: packages, /etc, services, dotfiles.
#
# Idempotent: every step is skipped when it is already in place, so it is safe
# to re-run after a partial failure. Home Manager owns the user-level config
# and CLI tools (install.sh); this script owns everything below that.
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
cd "$DOTFILES"

log() { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

[ -f /etc/arch-release ] || die "this script targets Arch-based systems only"
[ "$(id -u)" -ne 0 ] || die "run as your user, not root: sudo is requested per step"
command -v pacman >/dev/null || die "pacman not found"
[ -f system/pkglist.txt ] || die "system/pkglist.txt is missing; run this from the repo"

if ! command -v nix >/dev/null && [ ! -x /nix/var/nix/profiles/default/bin/nix ]; then
  die "Nix is required. Install it first:
  curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
then re-run $0"
fi

# One sudo prompt for the whole run. With SUDO_ASKPASS set (a GUI askpass such
# as Zenity) `-A` lets the run work without a TTY; otherwise sudo asks normally.
if [ -n "${SUDO_ASKPASS:-}" ]; then
  SUDO=(sudo -A)
else
  SUDO=(sudo)
fi

log "requesting sudo"
"${SUDO[@]}" -v || die "sudo is required"

# 1. pacman packages ---------------------------------------------------------
log "checking packages from system/pkglist.txt"
mapfile -t wanted < <(grep -vE '^[[:space:]]*(#|$)' system/pkglist.txt)
mapfile -t missing < <(pacman -T "${wanted[@]}" 2>/dev/null || true)

if [ ${#missing[@]} -eq 0 ]; then
  echo "all ${#wanted[@]} packages already installed"
else
  echo "installing ${#missing[@]} of ${#wanted[@]} packages"
  if ! "${SUDO[@]}" pacman -S --needed --noconfirm "${missing[@]}"; then
    # A batch failure is usually one unavailable package (an extra repo that is
    # not configured yet). Retry one by one so the rest still lands.
    warn "batch install failed; retrying package by package"
    failed=()
    for pkg in "${missing[@]}"; do
      "${SUDO[@]}" pacman -S --needed --noconfirm "$pkg" >/dev/null 2>&1 || failed+=("$pkg")
    done
    if [ ${#failed[@]} -gt 0 ]; then
      warn "could not install: ${failed[*]}"
      warn "add the missing repositories (endeavouros, warpdotdev) to /etc/pacman.conf"
    fi
  fi
fi

# 2. /etc configuration ------------------------------------------------------
log "installing /etc configuration"
while IFS= read -r -d '' src; do
  rel="${src#system/etc/}"
  if cmp -s "$src" "/etc/$rel"; then
    continue
  fi
  echo "  /etc/$rel"
  "${SUDO[@]}" install -Dm644 "$src" "/etc/$rel"
done < <(find system/etc -type f -print0 | sort -z)

# systemd caches unit files; without this a unit that was just installed (or was
# a dangling link) is still read from the old cache during the step below.
"${SUDO[@]}" systemctl daemon-reload

# 3. services ----------------------------------------------------------------
log "enabling services"
while read -r scope unit _; do
  case "$scope" in '' | '#'*) continue ;; esac
  args=()
  [ "$scope" = user ] && args+=(--user)
  if systemctl "${args[@]}" is-enabled "$unit" >/dev/null 2>&1; then
    continue
  fi
  echo "  $scope: $unit"
  systemctl "${args[@]}" enable --now "$unit" 2>/dev/null ||
    warn "$unit could not be enabled (no session bus?)"
done <system/services.txt

# 4. firewall ----------------------------------------------------------------
log "applying firewalld rules"
if ! systemctl is-active --quiet firewalld.service; then
  warn "firewalld is not active; skipping firewall rules"
else
  zone="$(firewall-cmd --get-default-zone)"
  changed=0
  while read -r kind value _; do
    case "$kind" in '' | '#'*) continue ;; esac
    [ -n "$value" ] || continue
    if firewall-cmd --permanent --zone="$zone" --query-"$kind"="$value" >/dev/null 2>&1; then
      continue
    fi
    echo "  $kind: $value"
    "${SUDO[@]}" firewall-cmd --permanent --zone="$zone" --add-"$kind"="$value" >/dev/null ||
      warn "could not add $kind $value to zone $zone"
    changed=1
  done <system/firewall.conf
  if [ "$changed" -eq 1 ]; then
    "${SUDO[@]}" firewall-cmd --reload >/dev/null
  fi
fi

# 5. dotfiles and user packages ---------------------------------------------
log "activating Home Manager"
./install.sh

# 6. Noctalia plugin patch ---------------------------------------------------
log "patching the screen-toolkit panel"
./system/apply-screen-toolkit-patch.sh

# 7. Niri gesture sensitivity patch -----------------------------------------
log "building niri with lighter three-finger gestures"
./system/build-niri-patched.sh

log "done"
echo "Log out and back in (or reboot) so greetd and the session pick up the changes."
