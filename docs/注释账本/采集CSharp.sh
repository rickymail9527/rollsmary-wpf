#!/usr/bin/env bash
# 只读采集 C# 注释 → 原始/CSharp 与 按CSharp项目
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LEDGER="$(cd "$(dirname "$0")" && pwd)"
CS="$ROOT/RollsMary"
RAW="$LEDGER/原始/CSharp"
BY="$LEDGER/按CSharp项目"

mkdir -p "$RAW" "$BY"
cd "$ROOT"

echo "正在采集 C# 注释自 $CS ..."

rg -n "//.*[\p{Han}]|/\*.*[\p{Han}]|^\s*\*.*[\p{Han}]|///.*[\p{Han}]" "$CS" -g "*.cs" --no-heading 2>/dev/null \
  > "$RAW/全部中文注释.txt" || true

rg -n "///\s*<(summary|remarks|param|returns|exception)" "$CS" -g "*.cs" --no-heading -i 2>/dev/null \
  > "$RAW/Xml文档标签.txt" || true

rg -n "///" "$CS" -g "*.cs" --no-heading 2>/dev/null \
  | rg "[\p{Han}]|TODO|NOTE|WARN|login|Login|连接|数据库" \
  > "$RAW/Xml文档精选.txt" || true

rg -n "^\s*//.*" "$CS" -g "*.cs" --no-heading 2>/dev/null \
  | rg -i "login|password|connection|database|TODO|FIXME|HACK|NOTE|BUG|不要|注意|坑|临时|demo|测试|厅柜|公司|班次|权限|密码|连接|数据库|登录" \
  > "$RAW/关键词斜杠注释.txt" || true

rg -n "Login|登录|mUsr|GetLoginInfo|LoginInfo|ProcessLogin" "$CS" -g "*.cs" --no-heading 2>/dev/null \
  | rg "^\s*//|///|/\*|\*" \
  > "$RAW/登录相关注释.txt" || true

rg -n "登录|LoginInfo|ProcessLogin|GetLoginInfo" "$CS" -g "*.cs" --no-heading 2>/dev/null \
  > "$RAW/登录相关任意行.txt" || true

rg -n "/\*|\*/|^\s*\*[^/]" "$CS" -g "*.cs" --no-heading 2>/dev/null \
  | rg "[\p{Han}]|TODO|NOTE|login|Login|Connection|数据库" \
  > "$RAW/块注释精选.txt" || true

: > "$RAW/按项目中文注释文件数.txt"
for d in "$CS"/*/; do
  name=$(basename "$d")
  cnt=$(rg -l "[\p{Han}]" "$d" -g "*.cs" 2>/dev/null | wc -l)
  if [[ "${cnt// /}" -gt 0 ]]; then
    echo "$cnt $name" >> "$RAW/按项目中文注释文件数.txt"
  fi
done
sort -rn "$RAW/按项目中文注释文件数.txt" -o "$RAW/按项目中文注释文件数.txt" || true

# 业务主项目全量分册（凡目录存在且有 .cs 即采；空文件可后删）
# 旧版只采了 9 个项目，Marker/Settlement/TeleBet/Queue/WebAPI 等大量缺失
while IFS= read -r d; do
  name=$(basename "$d")
  # 跳过纯测试与极杂目录（仍保留在 全部中文注释.txt）
  case "$name" in
    *.Tests|*.FlowTests|*UnitTest*|packages|bin|obj) continue ;;
  esac
  if compgen -G "$d"/*.cs >/dev/null 2>&1 || find "$d" -name '*.cs' -print -quit 2>/dev/null | grep -q .; then
    rg -n "//.*[\p{Han}]|///.*[\p{Han}]|^\s*\*.*[\p{Han}]" "$d" -g "*.cs" --no-heading 2>/dev/null \
      > "$BY/中文注释-$name.txt" || true
    # 去掉空文件
    if [[ ! -s "$BY/中文注释-$name.txt" ]]; then
      rm -f "$BY/中文注释-$name.txt"
    fi
  fi
done < <(find "$CS" -mindepth 1 -maxdepth 1 -type d | sort)

{
  echo "cs文件数: $(find "$CS" -name '*.cs' 2>/dev/null | wc -l)"
  echo "中文注释行: $(wc -l < "$RAW/全部中文注释.txt")"
  echo "xml文档标签: $(wc -l < "$RAW/Xml文档标签.txt")"
  echo "xml文档精选: $(wc -l < "$RAW/Xml文档精选.txt")"
  echo "关键词斜杠注释: $(wc -l < "$RAW/关键词斜杠注释.txt")"
  echo "登录相关注释: $(wc -l < "$RAW/登录相关注释.txt")"
  echo "登录相关任意行: $(wc -l < "$RAW/登录相关任意行.txt")"
  echo "块注释精选: $(wc -l < "$RAW/块注释精选.txt")"
  echo "生成时间: $(date -Iseconds)"
  for f in "$BY"/中文注释-*.txt; do
    [[ -f "$f" ]] && echo "$(basename "$f"): $(wc -l < "$f")"
  done
} | tee "$RAW/CSharp统计.txt"

echo "完成。仅写入 $LEDGER"
du -sh "$RAW" "$BY"
