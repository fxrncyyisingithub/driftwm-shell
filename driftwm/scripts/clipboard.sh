#!/usr/bin/env bash
cliphist list | fuzzel --dmenu -p "󰅌  " -w 52 -l 12 | cliphist decode | wl-copy
