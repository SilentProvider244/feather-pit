#!/bin/sh
# Plays the rules through. LUAU is a Luau command line program.
set -e
cd "$(dirname "$0")"
for t in rules free; do
	f="$(mktemp -d)/$t.luau"
	{ sed '/^--!strict/d' world.luau; echo 'do'; sed '/^--!strict/d' ../scripts/feather_pit.luau; echo 'end'; cat $t.luau; } > "$f"
	"${LUAU:-luau}" "$f"
done
