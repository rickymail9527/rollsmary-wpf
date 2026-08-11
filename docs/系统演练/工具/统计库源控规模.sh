#!/usr/bin/env bash
# 只读：统计 DB-Source Control 规模
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
DB="$ROOT/DB-Source Control"
OUT="$(cd "$(dirname "$0")/.." && pwd)/清单/库源控规模.txt"
mkdir -p "$(dirname "$OUT")"

{
  echo "# DB-Source Control 规模"
  echo "# 生成: $(date -Iseconds)"
  echo
  for d in "$DB"/*/; do
    name=$(basename "$d")
    tables=$(find "$d" -path '*/Tables/*.sql' 2>/dev/null | wc -l)
    sps=$(find "$d" -path '*/Stored Procedures/*.sql' 2>/dev/null | wc -l)
    funcs=$(find "$d" -path '*/Functions/*.sql' 2>/dev/null | wc -l)
    views=$(find "$d" -path '*/Views/*.sql' 2>/dev/null | wc -l)
    echo "$name	tables=$tables	procs=$sps	funcs=$funcs	views=$views"
  done
  echo
  echo "## 登录相关对象是否存在"
  for f in \
    "RollsmaryDB/Tables/dbo.mUsr.sql" \
    "RollsmaryDB/Tables/dbo.mCompany.sql" \
    "RollsmaryDB/Tables/dbo.mCage.sql" \
    "RollsmaryDB/Tables/dbo.mCompanyLineGrp.sql" \
    "RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql" \
    "RollsmaryDB/Stored Procedures/spq.GetLoginInfo.sql"
  do
    if [[ -f "$DB/$f" ]]; then echo "OK  $f"; else echo "MISS $f"; fi
  done
} | tee "$OUT"
