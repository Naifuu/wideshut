#!/usr/bin/env bash
#
# <xbar.title>WideShut</xbar.title>
# <xbar.version>v1.1.0</xbar.version>
# <xbar.author>Naifuu</xbar.author>
# <xbar.author.github>Naifuu</xbar.author.github>
# <xbar.desc>Keep your Mac wide awake — even with the lid shut — while the screen goes dark.</xbar.desc>
# <xbar.dependencies>macos</xbar.dependencies>
# <xbar.abouturl>https://github.com/Naifuu/wideshut</xbar.abouturl>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
#
# WideShut — the lid is shut, but your Mac is wide awake.
#
# System stays awake via the `disablesleep` power flag (the only thing that
# survives a lid close on Apple Silicon). On enable we ALSO sleep the internal
# display, so the closed-lid panel goes dark instead of staying lit against the
# keyboard. (Truly powering the panel off in clamshell-without-monitor isn't
# exposed by macOS — display sleep + closed lid = no input to wake it = dark.)

PMSET=/usr/bin/pmset
SUDO=/usr/bin/sudo

# ── Toggle actions (menu items re-invoke this script as `$0 on|off|blank`) ──
case "${1:-}" in
  on)
    # Keep the whole system awake, then blank the internal panel.
    # If the sudo step fails (e.g. rule missing) we don't blank the screen.
    "$SUDO" -n "$PMSET" -a disablesleep 1 && "$PMSET" displaysleepnow
    exit $? ;;
  off)
    "$SUDO" -n "$PMSET" -a disablesleep 0
    exit $? ;;
  blank)
    "$PMSET" displaysleepnow
    exit 0 ;;
esac

# ── Menu rendering ──────────────────────────────────────────────────────────
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"

# `disablesleep` shows up as "SleepDisabled 1" in `pmset -g` when active;
# it's absent when off.
state="$("$PMSET" -g | awk 'tolower($1) ~ /sleepdisabled/ {print $2}')"

if [ "$state" = "1" ]; then
  # ── WIDE AWAKE ──
  echo "| sfimage=eye.fill sfcolor=#FF453A"
  echo "---"
  echo "WideShut — wide awake | color=#FF453A sfimage=eye.fill sfcolor=#FF453A"
  echo "Lid can be shut; system stays awake, screen dark. | size=12 color=#8E8E93"
  echo "---"
  echo "Let it sleep normally | sfimage=moon.zzz.fill bash=\"$SELF\" param1=off terminal=false refresh=true"
  echo "Blank display now | sfimage=moon.fill bash=\"$SELF\" param1=blank terminal=false"
else
  # ── NORMAL SLEEP ──
  echo "| sfimage=eye.slash"
  echo "---"
  echo "WideShut — normal sleep | color=#8E8E93 sfimage=eye.slash"
  echo "Your Mac sleeps as usual (including lid close). | size=12 color=#8E8E93"
  echo "---"
  echo "Keep awake — lid can be shut | sfimage=eye.fill bash=\"$SELF\" param1=on terminal=false refresh=true"
fi

echo "---"
echo "⚠︎ Don't run in a closed bag — no airflow | size=12 color=#FF9F0A"
echo "Works on battery too; keep an eye on charge | size=11 color=#8E8E93"
echo "---"
echo "Refresh | refresh=true sfimage=arrow.clockwise"
echo "About WideShut… | href=https://github.com/Naifuu/wideshut sfimage=info.circle"
