#!/usr/bin/env bash
# 只读：从 DB-Source Control SP 头/注释中抽取含 exec 的行 → 清单（非保证可跑）
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
SPDIR="$ROOT/DB-Source Control/RollsmaryDB/Stored Procedures"
OUTDIR="$ROOT/docs/系统演练/清单"
mkdir -p "$OUTDIR"
OUT="$OUTDIR/注释exec-可参考清单.tsv"
LOGIN_OUT="$OUTDIR/注释exec-登录相关.txt"

{
  echo -e "file\tline\texcerpt"
  # case-insensitive exec in first 80 lines-ish via rg with path
  rg -n -i --no-heading 'exec[ \t\[]' "$SPDIR" -g '*.sql' 2>/dev/null \
    | head -5000 \
    | while IFS= read -r line; do
        # path:lineno:content
        f="${line%%:*}"
        rest="${line#*:}"
        ln="${rest%%:*}"
        content="${rest#*:}"
        # skip noise
        case "$content" in
          *EXEC\ *WriteErrorLog*|*exec\ spa.WriteErrorLog*) continue ;;
        esac
        base="$(basename "$f")"
        # escape tabs
        content_clean="$(printf '%s' "$content" | tr '\t' ' ' | cut -c1-200)"
        printf '%s\t%s\t%s\n' "$base" "$ln" "$content_clean"
      done
} > "$OUT"

{
  echo "# login-related exec lines (auto)"
  echo "# source SP dir; not guaranteed runnable on empty DB"
  rg -n -i 'exec' "$SPDIR" -g '*Login*' -g '*login*' 2>/dev/null | head -200 || true
  echo
  echo "# GetLoginInfo / ProcessLogin headers"
  rg -n -i 'exec' "$SPDIR/spq.GetLoginInfo.sql" "$SPDIR/spa.ProcessLogin.sql" \
    "$SPDIR/dbo.spqGetLoginInfo.sql" 2>/dev/null || true
} > "$LOGIN_OUT"

echo "wrote $OUT ($(wc -l < "$OUT") lines)"
echo "wrote $LOGIN_OUT"
