# driftwm-m3-dots

Material 3 Expressive desktop environment for **[driftwm](https://github.com/driftr-wm/driftwm)** powered by **Quickshell** and a procedural deep-space GLSL shader.

## Highlights

- **Procedural Deep-Space Shader (`bg.glsl`)**: Resolution-independent volumetric star with optical diffraction spikes, Keplerian accretion disk, gravitational lensing, and multi-layer parallax stars. Includes an Eco toggle for static mode.
- **Modular Quickshell UI**:
  - **Multi-Monitor Floating Bar**: Launcher FAB, canvas bookmark jump-pads, Wayland taskbar, live MPRIS media pill, canvas telemetry chip, native SystemTray, and unified status capsule.
  - **Expressive Control Center**: Morphing 2x2 Quick Settings tiles, split-track volume slider, built-in per-app PipeWire volume mixer, output switcher, and Wi-Fi scanner.
  - **Central Dashboard (`Super + G`)**: Live CPU/RAM/GPU telemetry (NVIDIA + AMD/Intel), interactive 2D canvas minimap, MPRIS player with album art, calendar, utility dock (Screenshot, Screen OCR, Color Picker, Clipboard, Eco Shader), live M3 theme switcher (Violet, Rose, Sage, Indigo), and instant `IT`/`EN` toggle.
  - **Built-in M3 Launcher (`Super + D`)**: App search with inline calculator (`= expr`), shell runner (`> cmd`), and canvas/window jump (`@ target`).
  - **2D Canvas Radar (`Super + M`)**, **Power Menu (`Super + Esc`)**, **Localized Keybind Cheatsheet (`Super + F1`)**, and **Native Volume OSD**.

## Quick Install (Arch Linux)

```bash
git clone https://github.com/YOUR_USERNAME/driftwm-m3-dots.git
cd driftwm-m3-dots
./install.sh --deps
```

Omit `--deps` if you already have `driftwm`, `quickshell-git`, and `ttf-jetbrains-mono-nerd` installed.

## Keybindings

| Shortcut | Action |
| :--- | :--- |
| `Super + Enter` | Terminal (`kitty`) |
| `Super + D` | M3 Launcher (`=`, `>`, `@` modes) |
| `Super + G` | Central Dashboard |
| `Super + M` | 2D Canvas Minimap |
| `Super + F1` | Keybindings Cheatsheet (auto `IT`/`EN`) |
| `Super + Esc` | Power Menu (`L`/`S`/`E`/`R`/`P`) |
| `Super + Shift + T` | Cycle M3 Color Palette |
| `Super + 1..4` | Jump to Canvas Bookmark |
| `Super + A` / `W` / `Z` | Origin `[0,0]` / Overview / Fit Window |
| `Super + V` / `Shift+O` / `Shift+P` | Clipboard / Screen OCR / Color Picker |
| `Super + Shift + C` / `R` | Reload DriftWM / Restart Quickshell |
