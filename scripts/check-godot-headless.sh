#!/usr/bin/env bash
set -euo pipefail

project="$(cd "$(dirname "${BASH_SOURCE[0]}")/../godot" && pwd)"
engine="${GODOT:-godot}"
if ! command -v "$engine" >/dev/null; then
    echo "Install Godot 4 or set GODOT to the path of the Godot executable." >&2
    exit 127
fi

# Keep test preferences and saved clippings separate from the player's den.
scratch="$(mktemp -d "${TMPDIR:-/tmp}/quiet-ledger.XXXXXXXX")"
trap 'rm -rf -- "$scratch"' EXIT
export XDG_DATA_HOME="$scratch/data" XDG_CONFIG_HOME="$scratch/config"
"$engine" --headless --path "$project" --editor --import
for test in "$project"/tests/*.gd; do
    echo "Running ${test##*/}"
    "$engine" --headless --path "$project" --fixed-fps 60 --script "res://tests/${test##*/}"
done
