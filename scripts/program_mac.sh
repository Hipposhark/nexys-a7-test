#!/usr/bin/env bash

# Programs the Nexys A7 from a Mac using openFPGALoader.
# Assumes the Vivado-generated bitstream has already been copied to build/top.bit.

set -euo pipefail

BOARD="${1:-nexys_a7_100}"
BITSTREAM="${2:-build/top.bit}"

if [ ! -f "$BITSTREAM" ]; then
    echo "Bitstream not found: $BITSTREAM"
    echo "Build the design on the Linux server, then copy the .bit file back first."
    exit 1
fi

openFPGALoader -b "$BOARD" "$BITSTREAM"