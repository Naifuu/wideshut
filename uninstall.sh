#!/usr/bin/env bash
#
# WideShut uninstaller — restores normal sleep and removes everything.
#
set -euo pipefail

SUDOERS_FILE=/etc/sudoers.d/wideshut
SUPPORT_DIR="$HOME/.config/wideshut"
AGENT_LABEL="com.naifuu.wideshut.guard"
AGENT_PLIST="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"

echo "Removing WideShut…"

# Make sure we don't leave the machine unable to sleep.
sudo -n /usr/bin/pmset -a disablesleep 0 >/dev/null 2>&1 \
  || sudo /usr/bin/pmset -a disablesleep 0 || true
echo "✓ Normal sleep restored (disablesleep 0)"

# Guard agent
launchctl bootout "gui/$(id -u)/$AGENT_LABEL" >/dev/null 2>&1 \
  || launchctl unload "$AGENT_PLIST" >/dev/null 2>&1 || true
rm -f "$AGENT_PLIST"
rm -rf "$SUPPORT_DIR"
echo "✓ Removed guard agent"

# sudoers rule
if [ -f "$SUDOERS_FILE" ]; then
  sudo rm -f "$SUDOERS_FILE"
  echo "✓ Removed sudoers rule"
fi

# Plugin
PLUGIN_DIR="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)"
if [ -n "${PLUGIN_DIR:-}" ] && [ -f "$PLUGIN_DIR/wideshut.1h.sh" ]; then
  rm -f "$PLUGIN_DIR/wideshut.1h.sh"
  echo "✓ Removed plugin"
fi

# Login item (leave SwiftBar.app itself installed)
osascript -e 'tell application "System Events" to delete login item "SwiftBar"' >/dev/null 2>&1 || true

killall SwiftBar >/dev/null 2>&1 && open -a SwiftBar || true
echo "✓ Done. (SwiftBar itself is left installed — remove with: brew uninstall --cask swiftbar)"
