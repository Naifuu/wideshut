#!/usr/bin/env bash
#
# WideShut installer (run once)
#   1. Scoped sudoers rule so the menu can toggle sleep without a password.
#   2. Drops the SwiftBar plugin into your SwiftBar plugin folder.
#   3. Installs a guard LaunchAgent that disables sleep-blocking whenever
#      SwiftBar isn't running ("disable on exit").
#   4. Sets SwiftBar to launch at login and starts it.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_SRC="$REPO_DIR/plugins/wideshut.1h.sh"
GUARD_SRC="$REPO_DIR/bin/wideshut-guard.sh"
USER_NAME="$(whoami)"
SUDOERS_FILE=/etc/sudoers.d/wideshut

SUPPORT_DIR="$HOME/.config/wideshut"
GUARD_DST="$SUPPORT_DIR/wideshut-guard.sh"
AGENT_LABEL="com.naifuu.wideshut.guard"
AGENT_PLIST="$HOME/Library/LaunchAgents/$AGENT_LABEL.plist"

echo "WideShut installer"
echo "=================="

# ── 1. SwiftBar present? ────────────────────────────────────────────
if [ ! -d /Applications/SwiftBar.app ]; then
  echo "✗ SwiftBar not found. Install it first:"
  echo "    brew install --cask swiftbar"
  exit 1
fi
echo "✓ SwiftBar found"

# ── 2. sudoers rule (needs admin once) ──────────────────────────────
echo
echo "→ Installing sudoers rule (you'll be asked for your admin password)…"
TMP_SUDO="$(mktemp)"
cat > "$TMP_SUDO" <<EOF
# WideShut: let $USER_NAME toggle system sleep without a password.
# Scoped to exactly these two commands — nothing else is granted.
$USER_NAME ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 1, /usr/bin/pmset -a disablesleep 0
EOF

# Validate BEFORE installing so we never leave a broken sudoers file behind.
if ! visudo -cf "$TMP_SUDO" >/dev/null 2>&1; then
  echo "✗ Generated sudoers rule failed validation. Aborting."
  rm -f "$TMP_SUDO"
  exit 1
fi
sudo install -m 0440 -o root -g wheel "$TMP_SUDO" "$SUDOERS_FILE"
rm -f "$TMP_SUDO"
echo "✓ Installed $SUDOERS_FILE"

# ── 3. Install the plugin into SwiftBar's plugin folder ─────────────
PLUGIN_DIR="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)"
if [ -z "${PLUGIN_DIR:-}" ]; then
  # Space-free path on purpose — the plugin re-invokes itself by absolute path.
  PLUGIN_DIR="$HOME/.config/swiftbar/plugins"
  mkdir -p "$PLUGIN_DIR"
  defaults write com.ameba.SwiftBar PluginDirectory "$PLUGIN_DIR"
  echo "✓ Set SwiftBar plugin folder → $PLUGIN_DIR"
  echo "  (If SwiftBar still asks for a folder on first launch, pick this one.)"
fi
cp "$PLUGIN_SRC" "$PLUGIN_DIR/"
chmod +x "$PLUGIN_DIR/wideshut.1h.sh"
echo "✓ Installed plugin → $PLUGIN_DIR/wideshut.1h.sh"

# ── 4. Guard LaunchAgent — "disable on exit" ────────────────────────
mkdir -p "$SUPPORT_DIR"
install -m 0755 "$GUARD_SRC" "$GUARD_DST"
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$AGENT_PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>            <string>$AGENT_LABEL</string>
    <key>ProgramArguments</key> <array><string>$GUARD_DST</string></array>
    <key>RunAtLoad</key>        <true/>
    <key>StartInterval</key>    <integer>60</integer>
    <key>StandardOutPath</key>  <string>/dev/null</string>
    <key>StandardErrorPath</key><string>/dev/null</string>
</dict>
</plist>
EOF
# Reload cleanly whether or not it was already loaded.
launchctl bootout "gui/$(id -u)/$AGENT_LABEL" >/dev/null 2>&1 || true
launchctl bootstrap "gui/$(id -u)" "$AGENT_PLIST" 2>/dev/null \
  || launchctl load -w "$AGENT_PLIST"
echo "✓ Installed guard agent ($AGENT_LABEL) — sleep is restored if SwiftBar quits"

# ── 5. SwiftBar at login + launch ───────────────────────────────────
if ! osascript -e 'tell application "System Events" to get the name of every login item' 2>/dev/null | grep -q SwiftBar; then
  osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/SwiftBar.app", hidden:true}' >/dev/null 2>&1 || true
fi
echo "✓ SwiftBar set to launch at login"

killall SwiftBar >/dev/null 2>&1 || true
open -a SwiftBar
echo
echo "✓ Done. Look for the eye icon in your menu bar."
echo "  Click it → “Keep awake — lid can be shut.”"
echo "  It's install-once: SwiftBar auto-starts at login, so the eye is always there."
