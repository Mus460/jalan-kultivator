#!/bin/bash
# Prioritas rendah, paling lama WAKTU detik (bawaan 180). ./run.sh headless [arg godot] | ./run.sh win [arg godot]
G="$(ls "$LOCALAPPDATA"/Microsoft/WinGet/Packages/GodotEngine*/Godot_v4.8-stable_win64_console.exe | head -1)"
m=$1; shift
cd "$(dirname "$0")"
[ "$m" = headless ] && exec nice -n 15 timeout "${WAKTU:-180}" "$G" --headless --path game "$@"
exec nice -n 15 timeout "${WAKTU:-180}" "$G" --path game "$@"
