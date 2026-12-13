#!/usr/bin/env bash
# Argomenti: primary primary_cont tertiary surface_low outline_var
PRIMARY="$1"
PCONT="$2"
TERTIARY="$3"
SURFLOW="$4"
OUTLINE="$5"

# 1. Aggiorna DriftWM
CFG="$HOME/.config/driftwm/config.toml"
if [ -f "$CFG" ]; then
    sed -i "s/^border_color_focused = \".*\"/border_color_focused = \"$PRIMARY\"/" "$CFG"
    sed -i "s/^color = \".*\"/color = \"$TERTIARY\"/" "$CFG"
    driftwm msg action reload-config >/dev/null 2>&1
fi

# 2. Aggiorna Fuzzel
FZ="$HOME/.config/fuzzel/fuzzel.ini"
if [ -f "$FZ" ]; then
    P_HEX="${PRIMARY#\#}"
    PC_HEX="${PCONT#\#}"
    T_HEX="${TERTIARY#\#}"
    S_HEX="${SURFLOW#\#}"
    O_HEX="${OUTLINE#\#}"
    sed -i "s/^background=.*/background=${S_HEX}F2/" "$FZ"
    sed -i "s/^prompt=.*/prompt=${P_HEX}FF/" "$FZ"
    sed -i "s/^match=.*/match=${P_HEX}FF/" "$FZ"
    sed -i "s/^selection=.*/selection=${PC_HEX}FF/" "$FZ"
    sed -i "s/^selection-match=.*/selection-match=${T_HEX}FF/" "$FZ"
    sed -i "s/^border=.*/border=${O_HEX}FF/" "$FZ"
fi

# 3. Aggiorna SwayNC
SNC="$HOME/.config/swaync/style.css"
if [ -f "$SNC" ]; then
    sed -i "s/background: #4F378B;/background: $PCONT;/g; s/background: #D0BCFF;/background: $PRIMARY;/g" "$SNC"
    swaync-client -rs >/dev/null 2>&1
fi
