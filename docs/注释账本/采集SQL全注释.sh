#!/usr/bin/env bash
# 只读：采集「全部 SQL 注释」——不限于 exec / Remark
# 写入 docs/注释账本/ 仅
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LEDGER="$(cd "$(dirname "$0")" && pwd)"
RAW="$LEDGER/原始"
BYDB="$LEDGER/按库"
SQLALL="$RAW/SQL全注释"
mkdir -p "$RAW" "$BYDB" "$SQLALL"

# 全仓 SQL 根（业务树，排除 docs）
# 1) RedGate 源控  2) SSDT/Rollex  3) OP Tasks  4) Doc table_db  5) 顶层 CrmDB/RollsmaryDB 镜像若存在
mapfile -t SQL_ROOTS < <(
  for p in \
    "$ROOT/DB-Source Control" \
    "$ROOT/RollsMary/Rollex.Db" \
    "$ROOT/RollsMary/RollexAcct.Db" \
    "$ROOT/RollsMary/CRM.Db" \
    "$ROOT/RollsMary/RollsMary_Operate.Db" \
    "$ROOT/RollsMary/OP Tasks" \
    "$ROOT/RollsMary/Doc/table_db" \
    "$ROOT/CrmDB" \
    "$ROOT/RollsmaryDB"
  do
    [[ -d "$p" ]] && echo "$p"
  done
)

echo "SQL 根目录数: ${#SQL_ROOTS[@]}"
printf '  - %s\n' "${SQL_ROOTS[@]}"

mask_pw() {
  sed -E 's/[Pp]assword\s*=\s*[^,'\''" ]+/password=***/gi'
}

echo "======== SQL 全注释 [1/6] 行注释 -- ========"
# 所有以 -- 开头的行（含 ---- 分隔、中英注释）
rg -n "^\s*--" "${SQL_ROOTS[@]}" -g "*.sql" --no-heading 2>/dev/null \
  | mask_pw \
  > "$SQLALL/全部行注释--.txt" || true

echo "======== SQL 全注释 [2/6] 中文（任意行）========"
# SQL 文件中含汉字的行（注释+字符串都会进；检索用）
rg -n "[\p{Han}]" "${SQL_ROOTS[@]}" -g "*.sql" --no-heading 2>/dev/null \
  | mask_pw \
  > "$SQLALL/全部汉字行.txt" || true

echo "======== SQL 全注释 [3/6] 块注释 /* */ 相关行 ========"
rg -n "/\*|\*/|^\s*\*[^*/]|/\*\*" "${SQL_ROOTS[@]}" -g "*.sql" --no-heading 2>/dev/null \
  | mask_pw \
  > "$SQLALL/全部块注释相关行.txt" || true

echo "======== SQL 全注释 [4/6] 行注释中的汉字 ========"
rg -n "^\s*--.*[\p{Han}]" "${SQL_ROOTS[@]}" -g "*.sql" --no-heading 2>/dev/null \
  | mask_pw \
  > "$SQLALL/行注释中文.txt" || true

echo "======== SQL 全注释 [5/6] exec + Remark（兼容旧矿）========"
rg -n "^\s*exec |^\s*EXEC " "${SQL_ROOTS[@]}" -g "*.sql" --no-heading 2>/dev/null \
  | mask_pw \
  > "$RAW/全部exec样例.txt" || true

rg -n "Remark:|版面:|Task #|Prepared By:|Procedure Name:|版面：|說明：|说明：|注意：|备注：" \
  "${SQL_ROOTS[@]}" -g "*.sql" --no-heading 2>/dev/null \
  | mask_pw \
  > "$RAW/全部Remark与Task.txt" || true

rg -n "for demo|will delete|/\*for demo|demo will" "${SQL_ROOTS[@]}" -g "*.sql" --no-heading -i 2>/dev/null \
  > "$RAW/全部demo注释.txt" || true

echo "======== SQL 全注释 [6/6] 按库 / 按树分册 ========"
# RedGate 分库
DB="$ROOT/DB-Source Control"
for d in RollsmaryDB SunERPDB RollsMary_OperateDB CrmDB RollsMary_Rollsmary_ArchiveDB; do
  if [[ -d "$DB/$d" ]]; then
    rg -n "^\s*--" "$DB/$d" -g "*.sql" --no-heading 2>/dev/null \
      | mask_pw > "$BYDB/行注释--$d.txt" || true
    rg -n "^\s*--.*[\p{Han}]" "$DB/$d" -g "*.sql" --no-heading 2>/dev/null \
      | mask_pw > "$BYDB/行注释中文-$d.txt" || true
    rg -n "^\s*exec |^\s*EXEC " "$DB/$d" -g "*.sql" --no-heading 2>/dev/null \
      | mask_pw > "$BYDB/exec样例-$d.txt" || true
    rg -n "Remark:|Task #|版面:|版面：|說明：|说明：|注意：" "$DB/$d" -g "*.sql" --no-heading 2>/dev/null \
      | mask_pw > "$BYDB/Remark-$d.txt" || true
    rg -n "[\p{Han}]" "$DB/$d" -g "*.sql" --no-heading 2>/dev/null \
      | mask_pw > "$BYDB/汉字行-$d.txt" || true
  fi
done

# 其它树
for label_path in \
  "Rollex.Db:$ROOT/RollsMary/Rollex.Db" \
  "RollexAcct.Db:$ROOT/RollsMary/RollexAcct.Db" \
  "CRM.Db:$ROOT/RollsMary/CRM.Db" \
  "OP_Tasks:$ROOT/RollsMary/OP Tasks" \
  "Doc_table_db:$ROOT/RollsMary/Doc/table_db"
do
  label="${label_path%%:*}"
  path="${label_path#*:}"
  [[ -d "$path" ]] || continue
  rg -n "^\s*--" "$path" -g "*.sql" --no-heading 2>/dev/null \
    | mask_pw > "$SQLALL/行注释--$label.txt" || true
  rg -n "^\s*--.*[\p{Han}]" "$path" -g "*.sql" --no-heading 2>/dev/null \
    | mask_pw > "$SQLALL/行注释中文-$label.txt" || true
  rg -n "^\s*exec |^\s*EXEC " "$path" -g "*.sql" --no-heading 2>/dev/null \
    | mask_pw > "$SQLALL/exec样例-$label.txt" || true
done

# 公司/场馆（全注释上下文，不仅关键词行）
rg -n "CreateComp|CreateCompany|CENTRALCAGE|OKADA|越南皇冠|中央賬房|中央帳房|菲律賓岡田|mCompany|spzCreateCompany" \
  "${SQL_ROOTS[@]}" -g "*.sql" --no-heading 2>/dev/null \
  | mask_pw \
  | head -50000 > "$SQLALL/公司场馆命中-全SQL.txt" || true

# 兼容旧路径
mkdir -p "$RAW/残留SQL"
cp -f "$SQLALL/公司场馆命中-全SQL.txt" "$RAW/残留SQL/公司场馆相关命中.txt" 2>/dev/null || true

# 衍生
cut -d: -f1 "$RAW/全部exec样例.txt" 2>/dev/null | sort | uniq -c | sort -rn | head -100 \
  > "$RAW/exec样例最多的文件.txt" || true
rg -n "Login|login|mUsr|GetLogin|ProcessLogin" "$RAW/全部exec样例.txt" \
  > "$RAW/exec登录相关.txt" 2>/dev/null || true
rg -n "Login|login|mUsr|GetLogin|ProcessLogin" "$SQLALL/行注释中文.txt" \
  > "$SQLALL/行注释中文-登录相关.txt" 2>/dev/null || true
rg -n "exec (dbo\.|sp[aq]\.|api(Get|Set)\.|test\.|\[)" "$RAW/全部exec样例.txt" \
  > "$RAW/exec注释风格样例.txt" 2>/dev/null || true
rg -v "sp_addextendedproperty|sp_xml_preparedocument|sp_xml_removedocument" "$RAW/全部exec样例.txt" \
  > "$RAW/exec排除系统过程.txt" 2>/dev/null || true

# 统计
{
  echo "=== SQL 全注释采集 ==="
  echo "生成时间: $(date -Iseconds)"
  echo "SQL根:"
  printf '  %s\n' "${SQL_ROOTS[@]}"
  echo "sql_files_all_roots: $(find "${SQL_ROOTS[@]}" -name '*.sql' 2>/dev/null | wc -l)"
  echo "行注释--行数: $(wc -l < "$SQLALL/全部行注释--.txt")"
  echo "汉字行数: $(wc -l < "$SQLALL/全部汉字行.txt")"
  echo "行注释中文行数: $(wc -l < "$SQLALL/行注释中文.txt")"
  echo "块注释相关行: $(wc -l < "$SQLALL/全部块注释相关行.txt")"
  echo "exec行数: $(wc -l < "$RAW/全部exec样例.txt")"
  echo "remark行数: $(wc -l < "$RAW/全部Remark与Task.txt")"
  echo "--- 分册 ---"
  for f in "$BYDB"/行注释--*.txt "$BYDB"/行注释中文-*.txt "$SQLALL"/行注释--*.txt; do
    [[ -f "$f" ]] && echo "$(basename "$f"): $(wc -l < "$f")"
  done
} | tee "$SQLALL/SQL全注释统计.txt" | tee "$RAW/SQL统计.txt"

echo "完成 SQL 全注释 → $SQLALL"
du -sh "$SQLALL" "$RAW"
