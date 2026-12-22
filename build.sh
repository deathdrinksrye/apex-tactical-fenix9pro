#!/usr/bin/env bash
set -euo pipefail

# Build Apex Tactical for Garmin fēnix 9 Pro 47mm (or pass another device id as $1)
DEVICE="${1:-fenix9pro47mm}"
KEY="${CIQ_DEVELOPER_KEY:-$HOME/developer_key.der}"
OUT="bin/ApexTactical-${DEVICE}.prg"

if ! command -v monkeyc >/dev/null 2>&1; then
  echo "Error: 'monkeyc' not found on PATH. Install the Connect IQ SDK Manager and add the SDK bin/ directory to PATH." >&2
  exit 1
fi

if [[ ! -f "$KEY" ]]; then
  echo "Error: Developer key not found at $KEY. Generate one in VS Code (Monkey C: Generate a Developer Key) or set CIQ_DEVELOPER_KEY." >&2
  exit 1
fi

mkdir -p bin
monkeyc \
  -d "$DEVICE" \
  -f monkey.jungle \
  -o "$OUT" \
  -y "$KEY" \
  -w

echo "Built $OUT"
