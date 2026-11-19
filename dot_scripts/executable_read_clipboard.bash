#!/bin/bash

VOICE="${1:-Freya}"
TEXT="$(wl-paste 2>/dev/null)"

if [[ -z "$TEXT" ]]; then
    echo "Clipboard is empty."
    exit 1
fi

MODULE="phonon-$(printf '%s' "$VOICE" | tr 'A-Z ' 'a-z-')"

spd-say -C
spd-say -o "$MODULE" -- "$TEXT"
