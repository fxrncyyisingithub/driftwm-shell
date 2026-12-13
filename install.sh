#!/usr/bin/env bash
set -e

if [[ "$1" == "--deps" ]]; then
    PKGS="driftwm kitty swaync swaylock grim slurp wl-clipboard cliphist tesseract tesseract-data-eng tesseract-data-ita libnotify jq playerctl ttf-jetbrains-mono-nerd"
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
for dir in driftwm quickshell fuzzel swaync; do
    if [ -d "$HOME/.config/$dir" ]; then
        mkdir -p "$BACKUP"
        cp -r "$HOME/.config/$dir" "$BACKUP/"
    fi
done

mkdir -p ~/.config/{driftwm/scripts,quickshell,fuzzel,swaync}
cp driftwm/config.toml driftwm/bg.glsl ~/.config/driftwm/
cp driftwm/scripts/* ~/.config/driftwm/scripts/
chmod +x ~/.config/driftwm/scripts/*.py ~/.config/driftwm/scripts/*.sh
cp quickshell/* ~/.config/quickshell/
cp fuzzel/fuzzel.ini ~/.config/fuzzel/
cp swaync/style.css ~/.config/swaync/

echo "Done. Backup saved to $BACKUP (if any existed)."
echo "Reload DriftWM with Super+Shift+C and Quickshell with Super+Shift+R."
