#!/usr/bin/env bash
# 汇总统计 → 总统计.txt
set -euo pipefail
LEDGER="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$LEDGER/总统计.txt"
{
  echo "# 注释账本 · 总统计"
  echo "生成时间: $(date -Iseconds)"
  echo "账本根目录: $LEDGER"
  echo
  echo "## 磁盘占用"
  du -sh "$LEDGER" "$LEDGER/原始"/* 2>/dev/null || true
  echo
  echo "## SQL"
  cat "$LEDGER/原始/SQL统计.txt" 2>/dev/null || echo "（缺失 — 请运行 全量采集.sh）"
  echo
  echo "## C#"
  cat "$LEDGER/原始/CSharp/CSharp统计.txt" 2>/dev/null || echo "（缺失 — 请运行 采集CSharp.sh）"
  echo
  echo "## 其它类型"
  cat "$LEDGER/原始/其它/其它类型统计.txt" 2>/dev/null || echo "（缺失 — 请运行 采集其它.sh）"
  echo
  echo "## Office"
  cat "$LEDGER/原始/Office/Office统计.txt" 2>/dev/null || echo "（缺失 — 请运行 采集Office.sh）"
  echo
  echo "## 关键文件行数"
  for f in \
    "$LEDGER/原始/全部exec样例.txt" \
    "$LEDGER/原始/全部Remark与Task.txt" \
    "$LEDGER/原始/CSharp/全部中文注释.txt" \
    "$LEDGER/原始/其它/Xaml中文注释.txt" \
    "$LEDGER/原始/其它/Js注释.txt" \
    "$LEDGER/原始/Office/关键词命中.txt" \
    "$LEDGER/原始/Office/中文命中.txt"
  do
    if [[ -f "$f" ]]; then
      printf "%8d  %s\n" "$(wc -l < "$f")" "${f#$LEDGER/}"
    fi
  done
} | tee "$OUT"
echo "已写入 $OUT"
