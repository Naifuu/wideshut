#!/usr/bin/env bash
#
# WideShut uninstaller — restores normal sleep and removes everything.
#
set -euo pipefail

SUDOERS_FILE=/etc/sudoers.d/wideshut

echo "Removing WideShut…"

# Make sure we don't leave the machine unable to sleep.
sudo -n /usr/bin/pmset -a disablesleep 0 >/dev/null 2>&1 \
  || sudo /usr/bin/pmset -a disablesleep 0 || true
echo "✓ Normal sleep restored (disablesleep 0)"

if [ -f "$SUDOERS_FILE" ]; then
  sudo rm -f "$SUDOERS_FILE"
  echo "✓ Removed sudoers rule"
fi

PLUGIN_DIR="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)"
if [ -n "${PLUGIN_DIR:-}" ] && [ -f "$PLUGIN_DIR/wideshut.1h.sh" ]; then
  rm -f "$PLUGIN_DIR/wideshut.1h.sh"
  echo "✓ Removed plugin"
fi

killall SwiftBar >/dev/null 2>&1 && open -a SwiftBar || true
echo "✓ Done."
