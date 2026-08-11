#!/usr/bin/env bash
# 只读：列出 RollsMary 下主要工程目录
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
OUT="$(cd "$(dirname "$0")/.." && pwd)/清单/WPF模块目录.txt"
{
  echo "# RollsMary 顶层模块（目录）"
  echo "# 生成: $(date -Iseconds)"
  echo
  ls -1 "$ROOT/RollsMary" 2>/dev/null | while read -r name; do
    p="$ROOT/RollsMary/$name"
    [[ -d "$p" ]] || continue
    # skip obvious non-modules
    csproj=$(find "$p" -maxdepth 2 -name '*.csproj' 2>/dev/null | wc -l)
    echo "$name	csproj_nearby=$csproj"
  done
} | tee "$OUT"
