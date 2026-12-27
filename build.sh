#!/bin/sh
# Builds the mod into dist/feather-pit.
set -e
cd "$(dirname "$0")"
RUSTFLAGS="--remap-path-prefix=$PWD=feather-pit --remap-path-prefix=${CARGO_HOME:-$HOME/.cargo}=cargo --remap-path-prefix=${RUSTUP_HOME:-$HOME/.rustup}=rustup" cargo build --release --locked
rm -rf dist && mkdir -p dist/feather-pit
cp -r "${CARGO_TARGET_DIR:-target}/release/libfeather_pit.so" mod.toml icon.svg scripts README.md LICENSE LICENSE-VISE.txt dist/feather-pit/
echo "done: dist/feather-pit"
