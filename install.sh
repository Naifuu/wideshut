#!/usr/bin/env bash
#
# WideShut installer
#   1. Adds a tightly-scoped sudoers rule so the menu can toggle sleep
#      without a password prompt (limited to exactly two pmset commands).
#   2. Drops the SwiftBar plugin into your SwiftBar plugin folder.
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_SRC="$REPO_DIR/plugins/wideshut.1h.sh"
USER_NAME="$(whoami)"
SUDOERS_FILE=/etc/sudoers.d/wideshut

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

# ── 4. (Re)launch SwiftBar ──────────────────────────────────────────
killall SwiftBar >/dev/null 2>&1 || true
open -a SwiftBar
echo
echo "✓ Done. Look for the eye icon in your menu bar."
echo "  Click it → “Keep awake — lid can be shut.”"
