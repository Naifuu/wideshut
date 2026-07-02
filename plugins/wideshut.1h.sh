#!/usr/bin/env bash
#
# <xbar.title>WideShut</xbar.title>
# <xbar.version>v1.0.0</xbar.version>
# <xbar.author>Naifuu</xbar.author>
# <xbar.author.github>Naifuu</xbar.author.github>
# <xbar.desc>Keep your Mac wide awake — even with the lid shut. Toggles pmset disablesleep.</xbar.desc>
# <xbar.dependencies>macos</xbar.dependencies>
# <xbar.abouturl>https://github.com/Naifuu/wideshut</xbar.abouturl>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
#
# WideShut — the lid is shut, but your Mac is wide awake.
# One click flips the macOS `disablesleep` power flag (the only thing that
# survives a lid close on Apple Silicon). Click again to let it sleep.

PMSET=/usr/bin/pmset

# `disablesleep` shows up as "SleepDisabled 1" in `pmset -g` when active;
# it's absent (or 0) when off.
state="$("$PMSET" -g | awk 'tolower($1) ~ /sleepdisabled/ {print $2}')"

if [ "$state" = "1" ]; then
  # ── WIDE AWAKE ──────────────────────────────────────────────
  echo "| sfimage=eye.fill sfcolor=#FF453A"
  echo "---"
  echo "WideShut — wide awake | color=#FF453A sfimage=eye.fill sfcolor=#FF453A"
  echo "The lid can be shut; your Mac won't sleep. | size=12 color=#8E8E93"
  echo "---"
  echo "Let it sleep normally | sfimage=moon.zzz.fill bash=/usr/bin/sudo param1=-n param2=pmset param3=-a param4=disablesleep param5=0 terminal=false refresh=true"
else
  # ── NORMAL SLEEP ────────────────────────────────────────────
  echo "| sfimage=eye.slash"
  echo "---"
  echo "WideShut — normal sleep | color=#8E8E93 sfimage=eye.slash"
  echo "Your Mac sleeps as usual (including lid close). | size=12 color=#8E8E93"
  echo "---"
  echo "Keep awake — lid can be shut | sfimage=eye.fill bash=/usr/bin/sudo param1=-n param2=pmset param3=-a param4=disablesleep param5=1 terminal=false refresh=true"
fi

echo "---"
echo "⚠︎ Don't run in a closed bag — no airflow | size=12 color=#FF9F0A"
echo "Works on battery too; keep an eye on charge | size=11 color=#8E8E93"
echo "---"
echo "Refresh | refresh=true sfimage=arrow.clockwise"
echo "About WideShut… | href=https://github.com/Naifuu/wideshut sfimage=info.circle"
