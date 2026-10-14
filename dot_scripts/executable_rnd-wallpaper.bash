#!/usr/bin/env bash

WALLPAPER_DIR="$HOME/Pictures/wallpapers/gowall"

rnd() {
    local wallpaper

    wallpaper=$(find "$WALLPAPER_DIR" -type f | shuf -n 1) || return 1
    [ -f "$wallpaper" ] || return 1

    awww img \
        --transition-type fade \
        --transition-duration 2 \
        "$wallpaper"
}

rnd
