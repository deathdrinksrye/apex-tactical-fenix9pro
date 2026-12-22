#!/usr/bin/env bash
set -euo pipefail

DEVICE="${1:-fenix9pro47mm}"
KEY="${CIQ_DEVELOPER_KEY:-$HOME/developer_key.der}"
OUT="bin/SnowReport-${DEVICE}.prg"

if ! command -v monkeyc >/dev/null 2>&1; then
  echo "Error: 'monkeyc' not found on PATH." >&2
  exit 1
fi

if [[ ! -f "$KEY" ]]; then
  echo "Error: Developer key not found at $KEY. Set CIQ_DEVELOPER_KEY or generate one in VS Code." >&2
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
