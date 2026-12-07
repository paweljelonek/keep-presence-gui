# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and the project uses [Semantic Versioning](https://semver.org/).

## [0.9.0] - 2026-12-07

First public release (public preview).

### Added
- GTK3 system tray application that keeps the computer awake by simulating
  mouse movements or keyboard presses when idle.
- Configurable mode: mouse, keyboard, both, or scroll.
- Adjustable idle detection interval (5 s – 3600 s) and mouse movement
  distance (1 – 100 px); circular or diagonal cursor movement.
- Tray backends: XApp (Cinnamon / Linux Mint) with a fallback to
  AppIndicator3 (GNOME, XFCE, Ubuntu).
- Optional desktop notification each time a presence action fires.
- Persistent configuration in `~/.config/keep-presence-gui/`.
- Autostart on application launch and optional system autostart
  (`.desktop` entry in `~/.config/autostart/`).
- Single-instance enforcement and graceful shutdown on SIGINT / SIGTERM.
- `.deb` package (`Architecture: all`).

### Known limitations
- X11 only - Wayland is not supported due to pynput limitations.

[0.9.0]: https://github.com/paweljelonek/keep-presence-gui/releases/tag/v0.9.0
