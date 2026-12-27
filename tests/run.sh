#!/bin/sh
# Plays the rules through. LUAU is a Luau command line program.
set -e
cd "$(dirname "$0")"
for t in rules free; do
	f="$(mktemp -d)/$t.luau"
	{ sed '/^--!strict/d' world.luau; echo 'function NEW() setfenv(1, setmetatable({}, { __index = function(_, k) local v = getfenv(0)[k] if v == nil then error("unknown name " .. k) end return v end, __newindex = function(_, k) error("writes the global " .. k) end }))'; sed '/^--!strict/d' ../scripts/feather_pit.luau; echo 'end NEW()'; cat $t.luau; } > "$f"
	"${LUAU:-luau}" "$f"
done
