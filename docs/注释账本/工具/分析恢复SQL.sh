#!/usr/bin/env bash
# 只读分析：判断恢复 SQL 更像「仅结构」还是「含数据」
# 用法:
#   ./分析恢复SQL.sh /path/to/sql目录
#   ./分析恢复SQL.sh /path/to/单个.sql
# 不修改任何业务源码，不连数据库。
set -euo pipefail

TARGET="${1:-}"
if [[ -z "$TARGET" ]]; then
  echo "用法: $0 <SQL文件或目录>"
  echo "示例: $0 ~/restore-scripts"
  echo "      $0 ./full-export.sql"
  exit 1
fi

if [[ ! -e "$TARGET" ]]; then
  echo "路径不存在: $TARGET"
  exit 1
fi

mapfile -t FILES < <(
  if [[ -f "$TARGET" ]]; then
    printf '%s\n' "$TARGET"
  else
    find "$TARGET" -type f \( -iname '*.sql' -o -iname '*.SQL' \) 2>/dev/null | sort
  fi
)

if [[ ${#FILES[@]} -eq 0 ]]; then
  echo "未找到 .sql 文件"
  exit 1
fi

echo "=========================================="
echo " 恢复 SQL 分析报告（只读）"
echo " 目标: $TARGET"
echo " 文件数: ${#FILES[@]}"
echo " 时间: $(date -Iseconds)"
echo "=========================================="
echo

total_create_table=0
total_create_proc=0
total_insert=0
total_update=0
total_merge=0
total_lines=0
files_with_insert=0
files_with_create=0

echo "---- 分文件统计（CREATE TABLE / INSERT / 行数）----"
printf "%8s %8s %8s %10s  %s\n" "CREATE_T" "INSERT" "LINES" "判定" "文件"
printf "%8s %8s %8s %10s  %s\n" "--------" "------" "-----" "----" "----"

for f in "${FILES[@]}"; do
  # 忽略大小写的粗计数（够用，非完整 SQL 解析器）
  ct=$(rg -c -i --pcre2 '^\s*CREATE\s+TABLE\b' "$f" 2>/dev/null || true)
  cp=$(rg -c -i --pcre2 '^\s*CREATE\s+(PROC|PROCEDURE)\b' "$f" 2>/dev/null || true)
  ins=$(rg -c -i --pcre2 '^\s*INSERT\s+INTO\b' "$f" 2>/dev/null || true)
  # 行内也有 INSERT 的情况
  ins2=$(rg -c -i --pcre2 '\bINSERT\s+INTO\b' "$f" 2>/dev/null || true)
  if [[ "${ins2:-0}" -gt "${ins:-0}" ]]; then ins=$ins2; fi
  upd=$(rg -c -i --pcre2 '\bUPDATE\b' "$f" 2>/dev/null || true)
  mer=$(rg -c -i --pcre2 '\bMERGE\b' "$f" 2>/dev/null || true)
  lines=$(wc -l < "$f" | tr -d ' ')

  ct=${ct:-0}; cp=${cp:-0}; ins=${ins:-0}; upd=${upd:-0}; mer=${mer:-0}

  total_create_table=$((total_create_table + ct))
  total_create_proc=$((total_create_proc + cp))
  total_insert=$((total_insert + ins))
  total_update=$((total_update + upd))
  total_merge=$((total_merge + mer))
  total_lines=$((total_lines + lines))

  [[ "$ins" -gt 0 ]] && files_with_insert=$((files_with_insert + 1))
  [[ "$ct" -gt 0 || "$cp" -gt 0 ]] && files_with_create=$((files_with_create + 1))

  # 单文件粗判定
  if [[ "$ins" -ge 20 ]]; then
    kind="偏数据"
  elif [[ "$ins" -gt 0 && "$ct" -gt 0 ]]; then
    kind="结构+数据"
  elif [[ "$ct" -gt 0 || "$cp" -gt 0 ]]; then
    kind="偏结构"
  elif [[ "$ins" -gt 0 ]]; then
    kind="偏数据"
  else
    kind="不明"
  fi

  # 路径过长时截断显示
  show="$f"
  if [[ ${#show} -gt 70 ]]; then
    show="...${show: -67}"
  fi
  printf "%8d %8d %8d %10s  %s\n" "$ct" "$ins" "$lines" "$kind" "$show"
done

echo
echo "---- 合计 ----"
echo "CREATE TABLE 命中行: $total_create_table"
echo "CREATE PROC  命中行: $total_create_proc"
echo "INSERT INTO  命中行: $total_insert"
echo "UPDATE       命中行: $total_update"
echo "MERGE        命中行: $total_merge"
echo "总行数:              $total_lines"
echo "含 INSERT 的文件数:  $files_with_insert / ${#FILES[@]}"
echo "含 CREATE 的文件数:  $files_with_create / ${#FILES[@]}"
echo

echo "---- 总判定（启发式，非 100% 解析器）----"
if [[ "$total_insert" -ge 50 ]] || [[ "$files_with_insert" -ge 3 && "$total_insert" -ge 10 ]]; then
  echo "【结论】更像 **带数据恢复包（B/C）** — 恢复后有希望 mUsr_cnt > 0"
  echo "【建议】直接打到远程空库 → 跑:"
  echo "  SELECT COUNT(*) FROM dbo.mUsr;"
elif [[ "$total_create_table" -ge 10 || "$total_create_proc" -ge 20 ]] && [[ "$total_insert" -lt 10 ]]; then
  echo "【结论】更像 **仅结构（A）** — 恢复后对象有了，业务行可能仍是 0"
  echo "【建议】部署结构后仍要用有数源；或另找含 INSERT 的导出"
elif [[ "$total_insert" -gt 0 && "$total_create_table" -gt 0 ]]; then
  echo "【结论】像 **结构 + 少量/部分数据** — 恢复后务必查 mUsr/mCompany COUNT"
else
  echo "【结论】**无法从关键字判断** — 请打开最大文件看是否有 INSERT / bulk / bcp"
fi

echo
echo "---- 登录相关关键字（若出现在脚本中）----"
rg -n -i --no-heading "mUsr|ProcessLogin|GetLoginInfo|mCompany|mCage" "${FILES[@]}" 2>/dev/null \
  | head -30 || echo "（未命中或文件过大未扫全）"

echo
echo "完成。本工具不连接数据库、不修改文件。"
