#!/usr/bin/env bash
# 抽取 Office/PDF 文本到 原始/Office（业务树只读）
set -euo pipefail
LEDGER="$(cd "$(dirname "$0")" && pwd)"
python3 "$LEDGER/工具/抽取Office.py"
echo "Office 抽取完成 → $LEDGER/原始/Office"
du -sh "$LEDGER/原始/Office"
