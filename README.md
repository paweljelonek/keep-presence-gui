<p align="center">
  <img src="icon.png" alt="Keep Presence GUI icon" width="128">
</p>

<h1 align="center">Keep Presence GUI</h1>

<p align="center">
  A lightweight GTK3 tray app that keeps your computer awake - and your status
  on Teams, Slack or any other communicator "available" - by simulating mouse
  movements or key presses when you step away.
</p>

<p align="center">
  <a href="https://github.com/paweljelonek/keep-presence-gui/releases/latest"><img src="https://img.shields.io/github/v/release/paweljelonek/keep-presence-gui" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/paweljelonek/keep-presence-gui" alt="License: MIT"></a>
</p>

> [!IMPORTANT]
> **X11 only.** The underlying `pynput` library cannot synthesize input under Wayland.

## ✨ Features

- **System tray icon** with right-click menu (XApp on Cinnamon / Linux Mint,
  AppIndicator3 on GNOME, Ubuntu and XFCE).
- **Modes:** mouse movement, keyboard tap, both, or scroll.
- **Idle interval** (5 – 3600 s) and **mouse movement distance** (1 – 100 px)
  fully configurable; circular or diagonal cursor movement.
- **Optional desktop notification** each time an action fires.
- **Autostart** on application launch and optional **system autostart** via a
  `.desktop` entry in `~/.config/autostart/`.
- **Single-instance** - launching the app again exits immediately instead of
  stacking tray icons.
- Settings are kept in `~/.config/keep-presence-gui/`.

## ✅ Compatibility

| Distribution | Session | Status |
|---|---|---|
| Linux Mint 21.3 / 22.3 Cinnamon | X11 | ✅ Tested |
| Ubuntu / Debian derivatives with GNOME, XFCE | X11 | Should work (AppIndicator3 fallback) |
| Any distribution | Wayland | ❌ Not supported |

**Why X11 only?** The app synthesizes input through `pynput`, which under
Wayland cannot inject events into other applications - the compositor
intentionally isolates clients from each other. Check your session with
`echo $XDG_SESSION_TYPE` - it must print `x11`.

## 🚀 Installation

Download `keep-presence-gui_<version>_all.deb` from the
[latest release](https://github.com/paweljelonek/keep-presence-gui/releases/latest)
and install it:

```bash
sudo apt install ./keep-presence-gui_*_all.deb
```

`apt` pulls in all dependencies automatically - `python3-pynput`, GTK and a tray
backend (`gir1.2-xapp-1.0` on Mint, `gir1.2-ayatanaappindicator3-0.1` on GNOME
or `gir1.2-appindicator3-0.1` on XFCE). Launch the app from the menu
(**Keep Presence GUI**) or with `keep-presence-gui`.

To **update**, install a newer `.deb` the same way - your settings are kept.

## 🧹 Uninstall

```bash
sudo apt remove keep-presence-gui
rm -rf ~/.config/keep-presence-gui       # optional: remove your settings
rm -f  ~/.config/autostart/keep-presence-gui.desktop   # if you enabled system autostart
```

`apt remove` deletes the installed files; the two commands above also clean up
the per-user config and autostart entry the app created at runtime.

<details>
<summary><b>Alternative: run from source with Python</b></summary>

Use this for development or if you don't want to install a system package.

### Option A - system Python (recommended)

Uses `/usr/bin/python3` and inherits the system's pre-built GTK bindings
via `--system-site-packages`.

```bash
# 1. Install system dependencies (uncomment the line for your desktop)
sudo apt install python3-gi python3-pynput gir1.2-gtk-3.0 gir1.2-notify-0.7 \
    gir1.2-xapp-1.0                        # Cinnamon / Linux Mint
#   gir1.2-ayatanaappindicator3-0.1        # GNOME / Ubuntu
#   gir1.2-appindicator3-0.1               # XFCE

# 2. Clone and run
git clone https://github.com/paweljelonek/keep-presence-gui
cd keep-presence-gui
/usr/bin/python3 main.py
```

> `/usr/bin/python3` must be used explicitly. A pyenv shim points to a private
> Python install that does not inherit system site-packages even with
> `--system-site-packages`.

### Option B - pyenv

```bash
pkg-config --modversion glib-2.0   # check your GLib version
```

| GLib                   | PyGObject                      |
|------------------------|--------------------------------|
| < 2.80 (Ubuntu 22.04)  | `pip install "PyGObject<3.50"` |
| ≥ 2.80 (Ubuntu 24.04+) | `pip install PyGObject`        |

```bash
sudo apt install libgirepository1.0-dev libcairo2-dev pkg-config \
    gir1.2-gtk-3.0 gir1.2-notify-0.7 \
    gir1.2-xapp-1.0                        # Cinnamon / Linux Mint
#   gir1.2-ayatanaappindicator3-0.1        # GNOME / Ubuntu

git clone https://github.com/paweljelonek/keep-presence-gui
cd keep-presence-gui
pyenv virtualenv 3.12.11 keep-presence
pyenv local keep-presence
pip install "PyGObject<3.50"   # or just PyGObject on Ubuntu 24.04+
pip install -r requirements.txt
python main.py
```

#### `import gi` still fails inside a `--system-site-packages` venv

Check `home =` in `venv/pyvenv.cfg`. If it points at a pyenv Python, the venv
cannot see `/usr/lib/python3/dist-packages` where `apt`-installed `python3-gi`
lives - recreate the venv with `/usr/bin/python3` (Option A) or
`pip install PyGObject` inside the pyenv venv (Option B).

</details>

## 🛠 Usage

The app starts minimized in the system tray. **Right-click** the icon for the
menu; **left-click** (or double-click, depending on the desktop) opens the
configuration dialog.

### Tray menu

| Item                        | Action                                              |
|-----------------------------|-----------------------------------------------------|
| **Configure…**              | Open the configuration dialog                       |
| **Start / Pause**           | Toggle presence keeping                             |
| **Mode**                    | Quick-switch between mouse, keyboard, both, scroll  |
| **About Keep Presence GUI** | Show application info                               |
| **Quit**                    | Exit the application                                |

### Configuration dialog

| Setting                      | Description                                                   |
|------------------------------|---------------------------------------------------------------|
| **Mode**                     | mouse / keyboard / both / scroll                              |
| **Idle interval**            | seconds of inactivity before the action fires                 |
| **Mouse movement**           | pixels the cursor moves per action                            |
| **Circular mouse movement**  | cycle the cursor through 4 directions instead of one diagonal |
| **Start on launch**          | start presence keeping automatically when the app opens       |
| **Show notification**        | show a desktop notification each time an action is performed  |
| **Launch on system startup** | install / remove a `.desktop` entry in `~/.config/autostart/` |

> **Tip:** set the idle interval below your screensaver timeout (e.g. 240 s for
> a 300 s screensaver) so the action always fires before the screen blanks.

### Tray icon states

| Icon          | Meaning                        |
|---------------|--------------------------------|
| Green monitor | Presence keeping is **active** |
| Gray monitor  | Presence keeping is **paused** |

### Verifying "Launch on system startup" without rebooting

Enabling the toggle writes `~/.config/autostart/keep-presence-gui.desktop`.
You can validate it without a reboot:

```bash
cat ~/.config/autostart/keep-presence-gui.desktop
desktop-file-validate ~/.config/autostart/keep-presence-gui.desktop
```

Desktop environments that follow the XDG Autostart spec (Cinnamon, GNOME,
XFCE, …) read every `*.desktop` file in that directory on login.

### Tray icon not appearing (XFCE)

Make sure the panel has either the **Status Tray Plugin** (SNI /
AppIndicator) or the **Notification Area** plugin (XEmbed) added and visible.

## 🧑‍💻 Development

```bash
/usr/bin/python3 -m venv --system-site-packages venv   # system Python is required for gi
source venv/bin/activate
pip install -r requirements.txt
python main.py
```

Build the `.deb` with `./packaging/build-deb.sh` (output in `dist/`). For a
new release bump `VERSION` in `src/info.py` and add matching entries to
`packaging/changelog` and [CHANGELOG.md](CHANGELOG.md).

## 📦 Project structure

```
keep-presence-gui/
├── main.py                     # Entry point - signal handling, wiring
├── src/
│   ├── info.py                 # Package metadata (name, VERSION, STAGE)
│   ├── about.py                # Display-facing metadata
│   ├── config.py               # Load / save configuration
│   ├── config_dialog.py        # GTK3 configuration & about dialogs
│   ├── notification.py         # Desktop notifications via libnotify
│   ├── presence.py             # Presence-keeping loop (based on keep-presence)
│   ├── single_instance.py      # Lock file to prevent duplicate instances
│   ├── system_autostart.py     # Manage ~/.config/autostart .desktop entry
│   └── tray.py                 # System tray (XApp or AppIndicator3)
├── packaging/
│   ├── build-deb.sh            # Local .deb builder
│   ├── changelog               # Debian changelog
│   └── keep-presence-gui.desktop
├── icon.png                    # Tray icon - active state
├── icon-paused.png             # Tray icon - paused state
├── requirements.txt
├── CHANGELOG.md
├── LICENSE
└── README.md
```

## 📄 Credits & License

- **Original logic:** [carrot69/keep-presence](https://github.com/carrot69/keep-presence),
  licensed under [CC0-1.0](https://creativecommons.org/publicdomain/zero/1.0/) (public domain).
- **GUI wrapper:** Paweł Jelonek, licensed under [MIT](LICENSE).
