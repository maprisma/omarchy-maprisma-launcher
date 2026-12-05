# Maprisma Apps & Shortcuts for Omarchy

![Maprisma Apps & Shortcuts preview](preview.png)

**Your apps in one place: find, install, update and launch them, and give them global shortcuts.**
Ask an AI helper for the right app and install it with one click, see every update (pacman, AUR,
Flatpak, AppImage) in one list, open apps from folders, cards, icons or a 3D cube, and pick free keys
on a live keyboard map that shows which keys are yours and which are Omarchy's.

This plugin is the bar icon of **Maprisma Launcher**, a separate app. The first click installs its
AppImage from the app's GitHub release, checked against a pinned SHA-256; after that, a click opens it.

---

## Highlights

### ✦ Ask AI — Your Coding Agents and Model Servers
One `✦` button in the header connects your launcher to the AI tools already on your Omarchy desktop:
- **Cloud & CLI agents:** **Claude Code** (`claude`), **Codex** (`codex`), **Antigravity** (`agy`), **Hermes** (`hermes`), and **pi** (`pi` online models).
- **Model servers through pi or Hermes:** Models set up in `~/.pi/agent/models.json` (or Hermes' model server), for example **llama.cpp** at `127.0.0.1:8080` or **Ollama** at `127.0.0.1:11434`. Maprisma Launcher never starts a server for a question: if it is not running, Ask says so. Before you send, the Ask page names the helper and its address, and always shows that the helper may pass your question on to other services (for example a cloud model), which Maprisma Launcher cannot check. A model server uses no API tokens of an online service.
- **Find, install, update, explain, hide or unhide:** Ask for the right tool (*"Suggest a fast RAW photo editor"*, *"What can I update?"*, *"List my hidden apps"*). The core checks every suggested package against your real package managers (`pacman`, Flatpak, and optionally AUR).
- **Safe by design:** Helpers run locked down without file, shell, or MCP tools. Nothing is installed, updated, removed, or hidden without your click, and every package command is shown first and executed in the built-in terminal. Can be turned off anytime in **Settings › Apps & AI** (the `✦` button then opens direct package search).

### ⌨ Global Shortcuts & Live Owner-Coloured Key Map
Right-click any app and choose **Shortcut…** to manage global Hyprland keybindings without hand-editing config files:
- **Visual keyboard map coloured by owner:** Select modifiers (`Super`, `Shift`, `Ctrl`, `Alt`) and see every key on your keyboard coloured live:
  - **Green (`free`):** Available to assign immediately.
  - **Yellow (`yours`):** Already assigned in your custom bindings or Maprisma Launcher.
  - **Orange (`Omarchy default`):** Used by an Omarchy default binding (shows the exact action, e.g. *Omarchy's "Toggle window grouping"*).
- **Safe one-click Rebind:** Rebinding an Omarchy key cleanly unbinds the default only while your shortcut exists; removing your shortcut automatically brings the Omarchy default back.
- **One-step & two-step submap shortcuts:** Supports both direct keys (`Super + B`) and two-step chords (`Super + Alt + Space`, then `N`), plus app-specific desktop actions (e.g. *New Private Window*).
- **Validated by Hyprland:** Writes a single managed file sourced from `~/.config/hypr/bindings.conf` and validates with Hyprland before applying.

### ⬡ Deep Omarchy Integration
- **Launch & organise your way:** Narrow **List** view (A–Z, by group, or by origin) and wide views (**Folders**, **Cards** with package sizes and sources, **Icons**, and an interactive **3D Cube** that flips between your groups and app origins).
- **Window & workspace control:** See running instance counts at a glance; right-click to **Open in floating window**, **Open on workspace 1–10**, **Switch to window**, or **Close window** (with per-window or *Close all* submenu when multiple windows are open).
- **AI coding tools on the desktop:** Automatically discovers installed CLI coding agents (`claude`, `codex`, `pi`, `hermes`, `cursor-agent`, `opencode`, `aider`, `gemini`, `qwen`, …) so you can launch, group, or bind them like any desktop app.
- **Native Omarchy look & behaviour:** Follows your active Omarchy theme colours and Hyprland window corner rounding live; closes when clicking outside on Hyprland (configurable in **Settings › General**); supports 8 interface languages (`en`, `de`, `es`, `fr`, `it`, `ja`, `pt`, `zh`) and `F12` window screenshots with notes.
- **Optional dock:** Enable **Settings › Dock** for a screen-edge dock with pinned apps, running indicators, auto-hide, and hover magnification (uses `gtk-layer-shell`). It runs on Omarchy and any Hyprland, KDE Plasma (Wayland) and COSMIC; on GNOME the app says to use GNOME's own dock. When Omarchy's own dock sits on the same edge, Settings › Dock says so and offers a button to turn Omarchy's dock off (nothing changes without that click).

---

## ✦ Part of Maprisma

**Maprisma Launcher** is a companion of **[Maprisma](https://github.com/maprisma/maprisma)**: a visual map of your AI coding agents, cloud providers, local LLMs (llama.cpp, Ollama, Strata and more), models, MCP servers and skills on Omarchy. You connect them by drawing lines, and each change shows a preview and can be undone. Add it to the bar the same way: `omarchy plugin add https://github.com/maprisma/omarchy-maprisma`.

---

## Install

Add the plugin:

```sh
omarchy plugin add https://github.com/maprisma/omarchy-maprisma-launcher
```

Then **click the Maprisma Launcher icon in the bar**. The app is not there yet, so a small panel opens instead:

1. Click **Install Maprisma Launcher**. The panel downloads the official AppImage (version 0.5.7, 15.8 MB) from the [GitHub release](https://github.com/maprisma/launcher/releases), shows the progress and checks its SHA-256 fingerprint.
2. Click **Open Maprisma Launcher**. From now on, the bar icon opens and closes the app.

No administrator rights are needed: the app is saved for your user only, as `~/.local/bin/maprisma-launcher`. Without FUSE 2 the AppImage still runs (it unpacks itself first).

Prefer to install it yourself? Download `Maprisma-Launcher-0.5.7-x86_64.AppImage` from the [release page](https://github.com/maprisma/launcher/releases/tag/v0.5.7), check that its SHA-256 is `02b5f588440a73fb435354d5a7c8d1ef731ec388f96265fde07f73f3a6ba6924`, make it executable (`chmod +x Maprisma-Launcher-0.5.7-x86_64.AppImage`), and save it as `~/.local/bin/maprisma-launcher`. The plugin starts only that file, and only while its size and SHA-256 are the pinned ones; it never runs a `maprisma-launcher` found elsewhere on your `PATH`.

When a later version of this plugin pins a newer app release, the bar icon shows the install panel again: delete `~/.local/bin/maprisma-launcher`, then click **Install Maprisma Launcher**.

To remove the app: `rm ~/.local/bin/maprisma-launcher` (your settings stay in `~/.config/maprisma-launcher`). To remove the plugin:

```sh
omarchy plugin remove ubruckhaus.maprisma-launcher
```

(Removing the plugin leaves the `maprisma-launcher` application and your settings intact.)

---

## What the plugin does

A click on the bar icon runs `maprisma-launcher-toggle --check`. When the app is installed, `maprisma-launcher-toggle` invokes `~/.local/bin/maprisma-launcher --toggle` (the app keeps a single window and shows or hides it). When it is not, the widget opens its install panel (`Panel.qml`).

**The only program the toggle script starts** is `~/.local/bin/maprisma-launcher`, and only when it is a regular file of the user (not a link), in folders only the user may change (the same checks as the installer's), and its size and SHA-256 are still the ones pinned in `release-pin.sh`, the file the installer checks downloads against. Anything else there counts as not installed. The script sets `PATH=/usr/bin:/bin` before it runs anything, so nothing is looked up on the caller's `PATH`.

**Installer (only on the panel's Install button):** `maprisma-launcher-install` downloads one fixed file, `https://github.com/maprisma/launcher/releases/download/v0.5.7/Maprisma-Launcher-0.5.7-x86_64.AppImage`, with `curl` (HTTPS only, also for redirects; size and time limits). It keeps the file only if its size and SHA-256 match the values pinned in `release-pin.sh`, and places it as `~/.local/bin/maprisma-launcher` with a hard link that fails instead of replacing anything: if a file, link or folder is already there, nothing is changed. It also stops before downloading anything when `~/.local/bin` is not a real folder of the user that only the user may write to, or when a folder above it is a symlink or may be changed by other accounts (root-owned sticky folders such as `/tmp` are fine). It takes no arguments and never asks for root or administrator rights. Failed downloads and normal interruptions clean up the temporary file; an uncatchable kill may leave a temporary folder. This is the plugin's only network access, and it happens only after that click.

When the shell starts, the widget also runs `maprisma-launcher-toggle --dock` for the optional dock (**Settings › Dock** in the app, off by default; requires the `gtk-layer-shell` package). The script first reads the switch in the app's `~/.config/maprisma-launcher/settings.json` (`"dock_enabled": true` as a top-level key; read through a single open that refuses a link, never waits on a pipe, accepts only a regular file of the user and reads at most 1 MiB, and only when the folder `maprisma-launcher` and every folder above it pass the same checks as the installer's) and stops when it is off, before it looks at the app file at all; only when it is on does it start the checked copy above with `--dock`. Without the app installed, nothing happens. The plugin starts no background daemon and takes no text input.

## Languages

The install panel follows the system language (English, German, French, Spanish, Italian, Portuguese, Dutch, Polish), with English as the fallback. The app has its own language setting.

All settings, groups, and history belong to the app (`~/.config/maprisma-launcher`). On first run, the app imports existing groups and settings from the older App Manager plugin if present, leaving the old files untouched.

## Tests

`sh tests/test-toggle.sh` tests the toggle script with a mock app binary and notifier; `sh tests/test-install.sh` tests the installer against a fake `curl`.

## License

MIT, see [LICENSE](LICENSE).
