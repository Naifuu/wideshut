# WideShut 👁

**The lid is shut, but your Mac is wide awake.**

A one-click menu-bar toggle that keeps your Mac from sleeping — *even with the
lid closed, on battery, with no external display* — while letting the **screen
go dark**. It flips the one macOS power setting that actually survives a lid
close on Apple Silicon (`disablesleep`) and puts the internal display to sleep,
so the machine keeps working but the panel isn't left glowing under the lid.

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
- **Screen goes dark, system stays up.** Enabling also runs `displaysleepnow`,
  so the internal panel sleeps instead of glowing against the keyboard.
- Self-contained: `disablesleep` blocks idle sleep *and* lid-close sleep, so you
  don't need a separate caffeinate tool running alongside it.

### Why the screen goes *dark*, not fully *off*

Truly powering off the built-in panel in clamshell mode *without* an external
monitor isn't exposed by macOS — it's gated behind a WindowServer/SkyLight
private API that rejects unauthorized callers even with SIP disabled ([someone
spent 4 days proving this](https://alinpanaitiu.com/blog/turn-off-macbook-display-clamshell/)).
So WideShut does the next best thing: it **sleeps** the display. With the lid
shut there's no keyboard/trackpad input to wake it, so the backlight stays off —
same practical result (dark panel, no wasted light/heat), no private APIs.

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

The installer (**run once**) will:
1. Add `/etc/sudoers.d/wideshut` (asks for your admin password **once**),
   scoped to *exactly* `pmset -a disablesleep 1` and `... 0` — nothing else.
2. Copy the plugin into your SwiftBar plugin folder.
3. Install a **guard LaunchAgent** (see below) and set **SwiftBar to launch at
   login**, then start it.

You never "install" or "run" it again — SwiftBar auto-starts at login, so the
eye is always in your menu bar. If you ever quit SwiftBar, just reopen it
(Spotlight → *SwiftBar*, or `open -a SwiftBar`).

## Usage

Click the eye → **“Keep awake — lid can be shut.”** The eye turns red, the
screen sleeps; you can now close the lid and walk away. Click again → **“Let it
sleep normally.”**

## Disable on exit (the guard)

`disablesleep` is a **global system flag**, not tied to any process — so if
SwiftBar quit while WideShut was on, the Mac would be stuck awake with no eye to
turn it off. To prevent that, the installer adds a small guard LaunchAgent
(`com.naifuu.wideshut.guard`) that runs at login and every 60 s: **if SwiftBar
isn't running but sleep is still disabled, it restores normal sleep.** So
quitting WideShut (or a crash, or logout) reliably re-enables sleep.

## ⚠️ Important cautions

- **Never run it with the Mac sealed in a bag or sleeve.** Lid closed + no
  airflow + no sleep = heat with nowhere to go. Use it on an open surface.
- It runs on **battery** too, with no auto-sleep safety net — watch your charge.
- The display can still dim/lock; only *system* sleep is blocked (that's the
  point — the screen locking while the machine keeps working is usually what you
  want).

## Security note

`install.sh` writes one file, `/etc/sudoers.d/wideshut`. It lets your user run
exactly two commands as root without a password:

```
<you> ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 1, /usr/bin/pmset -a disablesleep 0
```

Nothing else is granted. Other `pmset` arguments still ask for a password. The
installer checks the rule with `visudo -cf` before it installs it, and sets the
file to `root:wheel`, mode `0440`. Read the rule in `install.sh` before you run
it. `./uninstall.sh` removes the file.

## Uninstall

```sh
./uninstall.sh
```

Restores normal sleep, removes the sudoers rule and the plugin.

## How it works

`plugins/wideshut.1h.sh` reads the current state from `pmset -g` and renders the
eye accordingly. Its menu actions re-invoke the same script with an argument:

- **on** → `sudo -n pmset -a disablesleep 1 && pmset displaysleepnow`
  (keep the system awake, then blank the internal display)
- **off** → `sudo -n pmset -a disablesleep 0`

A guard LaunchAgent (`bin/wideshut-guard.sh`) enforces "disable on exit" — see
[above](#disable-on-exit-the-guard).

The `sudo -n` is non-interactive and only succeeds because of the scoped sudoers
rule — so it never hangs waiting for a password. `displaysleepnow` needs no
privileges. If the `sudo` step fails, the `&&` ensures the screen is *not*
blanked, so a failed toggle never leaves you with a dark screen and no effect.

## License

[MIT](LICENSE) © Naifuu
