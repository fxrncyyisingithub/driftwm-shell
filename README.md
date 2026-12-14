# driftwm-m3-dots

A modular, native **Material 3 Expressive** desktop environment built with **Quickshell** for the infinite 2D canvas Wayland compositor **`driftwm`**.

## Architecture

```text
quickshell/
├── shell.qml                  # ShellRoot, IPC surface, lazy Loaders
├── ShellState.qml             # Overlay router & compatibility facade
├── config/                    # Config schema, Theme (Matugen), Motion tokens, I18n (IT/EN)
├── services/                  # DriftService, AudioService (PipeWire), MediaService,
│                              # NotificationService, CavaService, ShaderService,
│                              # SystemService, NetworkService, WeatherService
├── components/                # Reusable M3 Expressive primitives (Ripple, Surface, Buttons, Sliders...)
└── modules/
    ├── bar/                   # Adaptive top/bottom bar with bookmarks, taskbar, Cava & tray
    ├── dashboard/             # 3-column Bento dashboard (telemetry, quick controls, media, minimap, notes)
    ├── minimap/               # Interactive 2D canvas minimap (window drag & drop, off-screen radar, bookmarks)
    ├── switcher/              # Spatial window switcher (Super+Tab) with relative direction & distance
    ├── notifications/         # Native freedesktop notification server, toasts & history center
    ├── lockscreen/            # Native WlSessionLock + PAM lockscreen
    ├── popovers/              # Edge-anchored Clock/Calendar/Notifications, Media & Control Center popovers
    ├── osd/                   # Multi-mode OSD (Volume, Canvas Zoom, Keyboard Layout)
    ├── launcher/              # App launcher with calculator (=), shell runner (>), and canvas jump (@)
    ├── settings/              # Sidebar-navigated Settings & Shader Studio
    ├── cheatsheet/            # Keybinding reference overlay
    └── power/                 # Session power menu
```

## Keybindings (`driftwm`)

| Keybind | Action |
| :--- | :--- |
| `Super + Return` | Terminal (`kitty`) |
| `Super + D` | M3 App / Calc / Canvas Launcher |
| `Super + G` | Bento Dashboard |
| `Super + M` | 2D Spatial Canvas Minimap |
| `Super + Tab` | Spatial Window Switcher |
| `Super + N` | Native Notification Center |
| `Super + ,` | Shell Settings & Shader Studio |
| `Super + Shift + T` | Cycle Material 3 Palette |
| `Super + Shift + L` | Native PAM Lockscreen |
| `Super + F1` | Keybindings Cheatsheet |
| `Super + Escape` | Power Menu |

## Installation

```bash
git clone https://github.com/fxrncyy/driftwm-m3-dots.git
cd driftwm-m3-dots
./install.sh --deps   # Arch / CachyOS dependencies + config backup + install
```
