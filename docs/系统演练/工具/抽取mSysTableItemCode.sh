#!/usr/bin/env bash
# 只读：从 SP 文本统计 mSysTable wItemCode 字面量频次
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SPDIR="$ROOT/DB-Source Control/RollsmaryDB/Stored Procedures"
OUT="$ROOT/docs/系统演练/清单/mSysTable-ItemCode频次.txt"

{
  echo "# auto $(date -Iseconds)"
  echo "# source: $SPDIR"
  echo
  rg -o "wItemCode\s*=\s*'[^']+'" "$SPDIR" 2>/dev/null \
    | sed -E "s/.*'([^']+)'.*/\1/" \
    | sort | uniq -c | sort -rn | head -80
  echo
  echo "# client-ish item codes from Login/Main (sample)"
  rg -o 'wItemCode == "[^"]+"' "$ROOT/RollsMary/RollsMary.Core" --glob '*.cs' 2>/dev/null \
    | sed -E 's/.*wItemCode == "([^"]+)".*/\1/' | sort -u
} > "$OUT"

echo "wrote $OUT"
