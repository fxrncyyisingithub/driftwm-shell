#!/usr/bin/env bash
CFG="$HOME/.config/driftwm/config.toml"
BG="$HOME/.config/driftwm/bg.glsl"
if grep -q "uniform float u_time;" "$BG"; then
    sed -i 's/uniform float u_time;/const float u_time = 12.0;/' "$BG"
    notify-send -a "DriftWM" "Shader in modalità Eco (statico)"
else
    sed -i 's/const float u_time = 12.0;/uniform float u_time;/' "$BG"
    notify-send -a "DriftWM" "Shader in modalità Animata (60 FPS)"
fi
driftwm msg action reload-config >/dev/null 2>&1
