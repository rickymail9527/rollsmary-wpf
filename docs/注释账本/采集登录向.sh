#!/usr/bin/env bash
# 轻量登录向采集 → 仅写本目录
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT="$OUT_DIR/登录向采集原始.txt"
DB="$ROOT/DB-Source Control"

{
  echo "=== 登录向采集 $(date -Iseconds) ==="
  echo "ROOT=$ROOT"
  echo "WRITE_ONLY=$OUT_DIR"
  echo

  echo "=== *Login*.sql 中的 exec/Remark ==="
  if [[ -d "$DB" ]]; then
    rg -n "exec |Remark:|for demo|Task #|wHaveCounter|Check 外" \
      "$DB" -g "*Login*.sql" 2>/dev/null || true
    echo
    echo "=== GetLoginInfo 头注释 ==="
    rg -n "exec " \
      "$DB/RollsmaryDB/Stored Procedures/spq.GetLoginInfo.sql" \
      "$DB/RollsmaryDB/Stored Procedures/dbo.spqGetLoginInfo.sql" \
      2>/dev/null || true
    echo
    echo "=== ProcessLogin 关键注释 ==="
    rg -n "mUsr|wHaveCounter|Read Only|外線|FailCnt|ACTIVE" \
      "$DB/RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql" \
      2>/dev/null || true
  else
    echo "未找到 DB-Source Control"
  fi

  echo
  echo "=== 连接主机（密码已打码）==="
  rg -n "Data Source=|Initial Catalog=" "$ROOT/RollsMary" -g "*DBConfig*" 2>/dev/null \
    | sed -E 's/[Pp]assword=[^;"]*/Password=***/g' \
    | head -60 || true

  echo
  echo "=== 完成（未修改源文件）==="
} >"$OUT"

echo "已写入 $OUT ($(wc -l <"$OUT") 行)"
