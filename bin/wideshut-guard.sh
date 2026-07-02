#!/bin/sh
#
# WideShut guard — the safety net behind "disable on exit".
#
# `disablesleep` is a global system flag, not tied to any process, so if SwiftBar
# quits (or crashes, or you log out) while WideShut is on, the Mac would stay
# awake with no menu-bar eye to turn it off. This guard runs on a short interval
# (and at login) via a LaunchAgent: if SwiftBar isn't running but sleep is still
# disabled, it restores normal sleep. Result: quitting WideShut disables it.

PMSET=/usr/bin/pmset

# Is SwiftBar running? If yes, WideShut is in control — leave the flag alone.
if /usr/bin/pgrep -x SwiftBar >/dev/null 2>&1; then
  exit 0
fi

# SwiftBar is gone. If sleep is currently disabled, put it back.
state="$("$PMSET" -g | /usr/bin/awk 'tolower($1) ~ /sleepdisabled/ {print $2}')"
if [ "$state" = "1" ]; then
  /usr/bin/sudo -n "$PMSET" -a disablesleep 0
fi
