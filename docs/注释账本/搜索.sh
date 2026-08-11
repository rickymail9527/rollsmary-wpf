#!/usr/bin/env bash
# 搜索整个注释账本（不碰业务源码）
# 用法: ./搜索.sh '登录|GetLoginInfo'
set -euo pipefail
LEDGER="$(cd "$(dirname "$0")" && pwd)"
PATTERN="${1:-}"
if [[ -z "$PATTERN" ]]; then
  echo "用法: $0 '正则表达式'"
  echo "仅搜索 docs/注释账本。"
  exit 1
fi
rg -n --color=always "$PATTERN" \
  "$LEDGER/原始" \
  "$LEDGER/按库" \
  "$LEDGER/按CSharp项目" \
  "$LEDGER"/*.md \
  2>/dev/null | head -200
echo
echo "（仅显示前 200 条；完整搜索: rg -n '$PATTERN' $LEDGER）"
