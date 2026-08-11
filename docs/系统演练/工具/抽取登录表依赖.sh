#!/usr/bin/env bash
# 只读：从关键登录 SP 抽取 FROM/JOIN 表名 → 清单
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SPDIR="$ROOT/DB-Source Control/RollsmaryDB/Stored Procedures"
OUT="$ROOT/docs/系统演练/清单/登录SP-表依赖.txt"

{
  echo "# auto $(date -Iseconds)"
  echo
  for sp in spa.ProcessLogin.sql spq.GetLoginInfo.sql spq.GetRoleFunctionList.sql spq.GetSysTable.sql; do
    f="$SPDIR/$sp"
    echo "===== $sp ====="
    if [[ ! -f "$f" ]]; then echo "MISSING"; continue; fi
    # rough table tokens after FROM/JOIN
    rg -n -i '(\bFROM\b|\bJOIN\b)\s+(\[?dbo\]?\.)?\[?([A-Za-z0-9_]+)\]?' "$f" \
      | sed -E 's/.*\b(FROM|JOIN)\b[[:space:]]+(\[?dbo\]?\.)?\[?([A-Za-z0-9_]+)\]?.*/\3/I' \
      | grep -E '^[A-Za-z]' | sort -u
    echo
    echo "-- three-part / other db --"
    rg -n -i '[A-Za-z0-9_]+\.dbo\.[A-Za-z0-9_]+' "$f" || true
    echo
  done
} > "$OUT"

echo "wrote $OUT"
