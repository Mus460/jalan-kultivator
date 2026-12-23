#!/bin/bash
# Prioritas rendah, paling lama WAKTU detik (bawaan 180). ./run.sh headless [arg godot] | ./run.sh win [arg godot]
# Paling banyak satu jendela dan empat proses headless sekaligus; sisanya antre.
G="$(ls "$LOCALAPPDATA"/Microsoft/WinGet/Packages/GodotEngine*/Godot_v4.8-stable_win64_console.exe | head -1)"
m=$1; shift
cd "$(dirname "$0")"
[ "$m" = headless ] && n=4 || n=1
kunci=
while [ -z "$kunci" ]; do
	for i in $(seq $n); do
		k="${TMPDIR:-/tmp}/jalan_$m$i"
		if ! mkdir "$k" 2>/dev/null; then
			kill -0 "$(cat "$k/pid" 2>/dev/null || echo $$)" 2>/dev/null || rm -rf "$k"
			continue
		fi
		echo $$ > "$k/pid"; kunci=$k; break
	done
	[ -z "$kunci" ] && sleep 1
done
trap 'rm -rf "$kunci"' EXIT
[ "$m" = headless ] && set -- --headless --path game "$@" || set -- --path game "$@"
nice -n 15 timeout "${WAKTU:-180}" "$G" "$@"
