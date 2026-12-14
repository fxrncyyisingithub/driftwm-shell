#!/usr/bin/env bash
set -e

TARGET="${1:-#D0BCFF}"
MODE="${2:-dark}"
SCHEME="${3:-scheme-tonal-spot}"

if ! command -v matugen >/dev/null 2>&1; then
    notify-send "Matugen mancante" "Installa matugen (pacman -S matugen)" 2>/dev/null || true
    exit 0
fi

if [[ -f "$TARGET" ]]; then
    matugen image "$TARGET" -m "$MODE" -t "$SCHEME"
else
    [[ "$TARGET" != \#* ]] && TARGET="#$TARGET"
    matugen color hex "$TARGET" -m "$MODE" -t "$SCHEME"
fi
