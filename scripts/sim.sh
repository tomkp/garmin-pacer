#!/bin/sh
# Runs the data field on the simulator, starting it if need be. `sim.sh demo`
# builds in a made-up run (source/Demo.mc), as the simulator's activity
# doesn't move.
set -eu
cd "$(dirname "$0")/.."
device=fr165
jungles=monkey.jungle
if [ "${1:-}" = demo ]; then
    jungles="monkey.jungle;demo.jungle"
fi
. scripts/sdk.sh
scripts/key.sh
mkdir -p bin
monkeyc -f "$jungles" -d "$device" -y developer_key.der -o bin/sim.prg
. scripts/simulator.sh
monkeydo bin/sim.prg "$device"
