# WideShut 👁

**The lid is shut, but your Mac is wide awake.**

A one-click menu-bar toggle that keeps your Mac from sleeping — *even with the
lid closed, on battery, with no external display.* It flips the one macOS power
setting that actually survives a lid close on Apple Silicon: `disablesleep`.

> Named after *Eyes Wide Shut* — lid **shut**, eyes (and CPU) **wide** open.

---

## Why this exists

Tools like [KeepingYouAwake](https://github.com/newmarcel/KeepingYouAwake) and
`caffeinate` use macOS **power assertions**, which are ignored the moment you
close the lid. Apple's official clamshell mode keeps the Mac awake lid-closed,
but *requires* external power **and** an external display.

The old kext hacks that removed those requirements (NoSleep, Amphetamine
Enhancer) **don't work on Apple Silicon**. The one mechanism that still does is
the kernel flag toggled by:

```sh
sudo pmset -a disablesleep 1   # never sleep — survives lid close, no monitor needed
sudo pmset -a disablesleep 0   # back to normal
```

WideShut is just a neat, readable menu-bar wrapper around that flag — with a
tightly-scoped sudoers rule so it's one silent click instead of a password
prompt every time.

## What you get

- 👁 An eye in your menu bar: **red = wide awake**, **outline = normal sleep**.
- One click to toggle. No terminal, no password prompt after install.
- Self-contained: `disablesleep` blocks idle sleep *and* lid-close sleep, so you
  don't need a separate caffeinate tool running alongside it.

## Requirements

- macOS (Apple Silicon or Intel)
- [SwiftBar](https://github.com/swiftbar/SwiftBar) — the menu-bar plugin host:
  ```sh
  brew install --cask swiftbar
  ```

## Install

```sh
git clone https://github.com/Naifuu/wideshut.git
cd wideshut
./install.sh
```

The installer will:
1. Add `/etc/sudoers.d/wideshut` (asks for your admin password **once**),
   scoped to *exactly* `pmset -a disablesleep 1` and `... 0` — nothing else.
2. Copy the plugin into your SwiftBar plugin folder and launch SwiftBar.

## Usage

Click the eye → **“Keep awake — lid can be shut.”** The eye turns red; you can
now close the lid and walk away. Click again → **“Let it sleep normally.”**

## ⚠️ Important cautions

- **Never run it with the Mac sealed in a bag or sleeve.** Lid closed + no
  airflow + no sleep = heat with nowhere to go. Use it on an open surface.
- It runs on **battery** too, with no auto-sleep safety net — watch your charge.
- The display can still dim/lock; only *system* sleep is blocked (that's the
  point — the screen locking while the machine keeps working is usually what you
  want).

## Uninstall

```sh
./uninstall.sh
```

Restores normal sleep, removes the sudoers rule and the plugin.

## How it works

`plugins/wideshut.1h.sh` reads the current state from `pmset -g`, renders the
eye accordingly, and its toggle action runs `sudo -n pmset -a disablesleep 0|1`.
The `sudo -n` is non-interactive and only succeeds because of the scoped
sudoers rule — so it never hangs waiting for a password.

## License

[MIT](LICENSE) © Naifuu
