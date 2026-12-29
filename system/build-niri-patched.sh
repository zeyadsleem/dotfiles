#!/usr/bin/env bash
# Build niri 26.04 with lighter three-finger touchpad gestures.
#
# Upstream hardcodes the gesture distances:
#   - horizontal swipe between columns/tabs: 1200 -> 600
#   - vertical swipe between workspaces:      300 -> 150
# The patched binary is installed outside PATH at
# ~/.local/opt/niri-patched/niri and selected by the niri.service drop-in in
# .config/systemd/user/niri.service.d/10-patched-gestures.conf.
#
# Re-run after changing the patch. Requires network access for crates and,
# on a fresh machine, a user-local Rust toolchain via rustup.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="26.04"
URL="https://github.com/niri-wm/niri/archive/refs/tags/v${VERSION}.tar.gz"
SHA256="134c602d8e0d53413a52d6cd58f9ce7e79a07d03288ee0a51ba1abd5db1b1ad9"
PATCH="$SCRIPT_DIR/niri/gesture-sensitivity.patch"

BUILD_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/niri-patched-build"
ARCHIVE="$BUILD_DIR/niri-v${VERSION}.tar.gz"
SRC="$BUILD_DIR/niri-${VERSION}"
INSTALL_DIR="${NIRI_PATCHED_DIR:-$HOME/.local/opt/niri-patched}"
DEST="$INSTALL_DIR/niri"
STAMP="$INSTALL_DIR/.gesture-patch"
STATE="v${VERSION} $(sha256sum "$PATCH" | cut -d' ' -f1)"

if [ -x "$DEST" ] && [ -f "$STAMP" ] && [ "$(cat "$STAMP")" = "$STATE" ]; then
  echo "patched niri is up to date ($STATE)."
  exit 0
fi

export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v cargo >/dev/null 2>&1; then
  echo "==> installing a minimal user-local Rust toolchain"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
    sh -s -- -y --profile minimal --default-toolchain stable --no-modify-path
fi

mkdir -p "$BUILD_DIR"
if [ ! -f "$ARCHIVE" ]; then
  echo "==> downloading niri v${VERSION}"
  curl -fsSL -o "$ARCHIVE.part" "$URL"
  mv "$ARCHIVE.part" "$ARCHIVE"
fi

echo "${SHA256}  ${ARCHIVE}" | sha256sum -c - >/dev/null ||
  {
    echo "ERROR: checksum mismatch for $ARCHIVE" >&2
    exit 1
  }

echo "==> extracting and patching niri v${VERSION}"
rm -rf "$SRC"
tar -xzf "$ARCHIVE" -C "$BUILD_DIR"
patch -d "$SRC" -p1 --forward <"$PATCH"

echo "==> building patched niri (release)"
(
  cd "$SRC"
  cargo build --release --locked --features default --jobs "${NIRI_BUILD_JOBS:-2}"
)

echo "==> installing to $DEST"
install -Dm755 "$SRC/target/release/niri" "$DEST"
install -d "$INSTALL_DIR"
printf '%s\n' "$STATE" >"$STAMP"
"$DEST" --version
rm -rf "$SRC"

echo "done. Log out and back in to start the patched compositor."
