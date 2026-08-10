#!/usr/bin/env bash
# 全量只读采集：SQL + C# + 其它 + Office → 仅 docs/注释账本/
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LEDGER="$(cd "$(dirname "$0")" && pwd)"
DB="$ROOT/DB-Source Control"
RAW="$LEDGER/原始"
BYDB="$LEDGER/按库"

mkdir -p "$RAW" "$BYDB"

echo "======== [1/5] SQL 全注释（-- / 汉字 / 块 / exec / 全树）========"
bash "$LEDGER/采集SQL全注释.sh"

rg -n "TODO|FIXME|HACK|XXX|注意：|不要|坑" "$ROOT/RollsMary" -g "*.cs" --no-heading 2>/dev/null \
  | head -5000 > "$RAW/CSharp的TODO注释.txt" || true

find "$ROOT/RollsMary/Module Spec" "$ROOT/RollsMary/Doc" "$ROOT/RollsMary/OP Tasks" -type f 2>/dev/null \
  | head -5000 > "$RAW/模块规格与Doc文件列表.txt" || true

echo "======== [2/5] C# ========"
bash "$LEDGER/采集CSharp.sh"

echo "======== [3/5] 其它 ========"
bash "$LEDGER/采集其它.sh"

echo "======== [4/5] Office ========"
bash "$LEDGER/采集Office.sh"

echo "======== [5/5] 汇总统计 ========"
bash "$LEDGER/工具/汇总统计.sh"

echo
echo "=== 全部完成（未修改业务源码）==="
echo "请打开: $LEDGER/总入口.md"
du -sh "$LEDGER"
