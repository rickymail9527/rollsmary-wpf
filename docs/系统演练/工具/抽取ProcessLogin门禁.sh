#!/usr/bin/env bash
# 只读：从 spa.ProcessLogin.sql 抽出门禁相关行，写入 清单/
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SP="$ROOT/DB-Source Control/RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql"
OUT="$ROOT/docs/系统演练/清单/ProcessLogin-门禁摘录.txt"

if [[ ! -f "$SP" ]]; then
  echo "missing SP: $SP" >&2
  exit 1
fi

{
  echo "# 自动摘录 $(date -Iseconds)"
  echo "# source: $SP"
  echo
  echo "## 用户过滤 / FailCnt / LineGrp / 密码 / ReadOnly"
  grep -n -E 'ACTIVE|FailCnt|Termination|HaveCounter|LineGrp|wPass|ReadOnly|Success|fnUTC8Now|TRUNCATE' "$SP" || true
  echo
  echo "## 文件行数"
  wc -l "$SP"
} > "$OUT"

echo "wrote $OUT"
