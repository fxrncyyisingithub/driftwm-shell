#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == "--deps" ]]; then
    PKGS="driftwm kitty grim slurp wl-clipboard cliphist tesseract tesseract-data-eng tesseract-data-ita libnotify jq playerctl matugen cava inter-font ttf-jetbrains-mono-nerd"
    AUR_PKGS="quickshell-git hyprpicker"
    if command -v doas >/dev/null 2>&1; then
        doas pacman -S --needed $PKGS
    else
        sudo pacman -S --needed $PKGS
    fi
    if command -v paru >/dev/null 2>&1; then
        paru -S --needed $AUR_PKGS
    elif command -v yay >/dev/null 2>&1; then
        yay -S --needed $AUR_PKGS
    else
        echo "Install manually from AUR: $AUR_PKGS"
    fi
fi

BACKUP="$HOME/.config/backup-driftwm-$(date +%Y%m%d_%H%M%S)"
for dir in driftwm quickshell fuzzel matugen; do
    if [ -d "$HOME/.config/$dir" ]; then
        mkdir -p "$BACKUP"
        cp -r "$HOME/.config/$dir" "$BACKUP/"
    fi
done

mkdir -p ~/.config/{driftwm/scripts,quickshell,fuzzel,matugen/templates,kitty,yazi,gtk-3.0,gtk-4.0}
mkdir -p ~/.local/bin

cp -r matugen/* ~/.config/matugen/
cp driftwm/config.toml driftwm/bg.glsl ~/.config/driftwm/
cp driftwm/scripts/* ~/.config/driftwm/scripts/
chmod +x ~/.config/driftwm/scripts/* 2>/dev/null || true

if [ -f driftwm/scripts/drift-shell ]; then
    cp driftwm/scripts/drift-shell ~/.local/bin/drift-shell
    chmod +x ~/.local/bin/drift-shell
fi

rm -rf ~/.config/quickshell/{config,services,components,modules,shell.qml,ShellState.qml,qmldir}
cp -r quickshell/* ~/.config/quickshell/

[ -f fuzzel/fuzzel.ini ] && cp fuzzel/fuzzel.ini ~/.config/fuzzel/
[ -d kitty ] && cp -r kitty/* ~/.config/kitty/

echo "Done. Backup saved to $BACKUP (if any existed)."
echo "Make sure ~/.local/bin is in your PATH, then reload DriftWM (Super+Shift+C) and Quickshell (Super+Shift+R)."
