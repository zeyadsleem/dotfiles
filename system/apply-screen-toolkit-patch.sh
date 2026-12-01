#!/usr/bin/env bash
# Apply the local screen-toolkit patch to Noctalia's materialized plugin copy.
#
# The panel width and the tile sizes are host-owned: Noctalia copies the
# plugin into ~/.local/state and reads plugin.toml from there, so editing the
# community source has no effect. The patch only touches layout numbers
# (panel width 380 -> 520, 30 px tiles -> 44 px, 16 px glyphs -> 24 px,
# label 11 -> 12 px, label width 100 -> 120).
#
# Re-run after installing or updating the plugin: materialization overwrites it.
set -euo pipefail

STATE="${XDG_STATE_HOME:-$HOME/.local/state}"
PLUGIN="$STATE/noctalia/plugins/materialized/community/screen-toolkit"
PATCH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/noctalia/screen-toolkit.patch"

if [ ! -d "$PLUGIN" ]; then
  echo "screen-toolkit is not installed yet."
  echo "Open Noctalia Settings -> Plugins, install 'Screen Toolkit', then re-run:"
  echo "  $0"
  exit 0
fi

if grep -qx 'width = 520' "$PLUGIN/plugin.toml" &&
  grep -q 'width = 44, height = 44' "$PLUGIN/panel.luau"; then
  echo "screen-toolkit panel patch already applied."
  exit 0
fi

if ! patch -p1 -d "$PLUGIN" --forward <"$PATCH"; then
  echo "ERROR: the patch did not apply. The plugin changed upstream;" >&2
  echo "update system/noctalia/screen-toolkit.patch against the new source." >&2
  exit 1
fi

grep -qx 'width = 520' "$PLUGIN/plugin.toml" ||
  { echo "ERROR: plugin.toml was not patched" >&2; exit 1; }

echo "applied the screen-toolkit panel patch (width 520, 44 px tiles)."
echo "Restart Noctalia to reload the plugin."
