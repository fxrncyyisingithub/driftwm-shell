#!/usr/bin/env bash
geom=$(slurp 2>/dev/null) || exit 0
text=$(grim -g "$geom" - | tesseract stdin stdout -l ita+eng 2>/dev/null | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
if [ -n "$text" ]; then
    printf "%s" "$text" | wl-copy
    notify-send -a "OCR" "Testo copiato negli appunti" "$(printf "\%.140s" "$text")"
else
    notify-send -a "OCR" "Nessun testo rilevato"
fi
