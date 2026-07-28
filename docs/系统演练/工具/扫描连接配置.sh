#!/usr/bin/env bash
# 只读：扫描连接串 Data Source / Catalog（密码打码）
# 产出：docs/系统演练/清单/连接配置矩阵.txt
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
OUT="$(cd "$(dirname "$0")/.." && pwd)/清单/连接配置矩阵.txt"
mkdir -p "$(dirname "$OUT")"

{
  echo "# 连接配置矩阵（密码已打码）"
  echo "# 生成: $(date -Iseconds)"
  echo "# 根: $ROOT"
  echo
  echo "path|DataSource|Catalog|UserId"
  rg -n --no-heading "connectionString=" "$ROOT/RollsMary" -g "*DBConfig*" -g "App.config" -g "Web.config" 2>/dev/null \
    | sed -E 's/[Pp]assword=[^;"]*/Password=***/g' \
    | while IFS= read -r line; do
        path="${line%%:*}"
        rest="${line#*:}"
        rest="${rest#*:}"  # drop line number if rg path:line:content - actually format path:line:content
        # rg --no-heading gives path:line:content
        content="${line#*:*:}"
        ds=$(echo "$content" | rg -o "Data Source=[^;\"']+" | head -1 | sed 's/Data Source=//')
        cat=$(echo "$content" | rg -o "Initial Catalog=[^;\"']+" | head -1 | sed 's/Initial Catalog=//')
        uid=$(echo "$content" | rg -o "User ID=[^;\"']+" | head -1 | sed 's/User ID=//')
        [[ -n "$ds$cat" ]] && echo "${path}|${ds:-}|${cat:-}|${uid:-}"
      done \
    | sort -u
} >"$OUT"

echo "Wrote $OUT ($(wc -l <"$OUT") lines)"
