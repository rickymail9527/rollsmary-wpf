#!/usr/bin/env bash
# 只读采集 XAML/JS/XML/config/ASPX/CSS/TXT 等 → 原始/其它
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LEDGER="$(cd "$(dirname "$0")" && pwd)"
RAW="$LEDGER/原始/其它"
mkdir -p "$RAW"
cd "$ROOT"

GLOBS=(--glob '!**/docs/**' --glob '!**/.git/**' --glob '!**/bin/**' --glob '!**/obj/**' --glob '!**/packages/**')

echo "正在采集其它类型注释..."

rg -n --no-heading "<!--" RollsMary -g "*.xaml" 2>/dev/null > "$RAW/Xaml注释.txt" || true
rg -n --no-heading "<!--.*[\p{Han}]|[\p{Han}].*-->" RollsMary -g "*.xaml" 2>/dev/null > "$RAW/Xaml中文注释.txt" || true
rg -n --no-heading "//.*[\p{Han}]|/\*.*[\p{Han}]" RollsMary -g "*.xaml" 2>/dev/null >> "$RAW/Xaml中文注释.txt" || true

rg -n --no-heading "^\s*//|/\*|\*/" -g "*.js" "${GLOBS[@]}" . 2>/dev/null \
  | head -80000 > "$RAW/Js注释.txt" || true
rg -n --no-heading "//.*[\p{Han}]|/\*.*[\p{Han}]" -g "*.js" "${GLOBS[@]}" . 2>/dev/null \
  | head -30000 > "$RAW/Js中文注释.txt" || true

rg -n --no-heading "<!--" -g "*.xml" -g "*.config" -g "*.resx" -g "*.dbml" -g "*.csproj" \
  "${GLOBS[@]}" . 2>/dev/null | head -80000 > "$RAW/XmlConfig注释.txt" || true
rg -n --no-heading "<!--.*[\p{Han}]" -g "*.xml" -g "*.config" -g "*.dbml" \
  "${GLOBS[@]}" . 2>/dev/null | head -30000 > "$RAW/XmlConfig中文注释.txt" || true

rg -n --no-heading "<!--|<%--|//|/\*" -g "*.aspx" -g "*.ascx" -g "*.asax" -g "*.asmx" -g "*.cshtml" -g "*.html" -g "*.htm" \
  "${GLOBS[@]}" . 2>/dev/null | head -50000 > "$RAW/AspxHtml注释.txt" || true
rg -n --no-heading "[\p{Han}]" -g "*.aspx" -g "*.cshtml" -g "*.html" "${GLOBS[@]}" . 2>/dev/null \
  | rg "<!--|//|/\*|<%--" | head -20000 > "$RAW/AspxHtml中文注释.txt" || true

rg -n --no-heading "/\*|\*/|^\s*//" -g "*.css" -g "*.scss" "${GLOBS[@]}" . 2>/dev/null \
  > "$RAW/Css注释.txt" || true

rg -n --no-heading "TODO|FIXME|注意|登录|Remark|说明|配置" -g "*.txt" "${GLOBS[@]}" . 2>/dev/null \
  | head -15000 > "$RAW/Txt关键词笔记.txt" || true

rg -n --no-heading "//|/\*" -g "*.json" "${GLOBS[@]}" --glob '!**/package-lock.json' . 2>/dev/null \
  | head -5000 > "$RAW/Json注释.txt" || true

cat "$RAW/Xaml中文注释.txt" "$RAW/Js中文注释.txt" \
    "$RAW/XmlConfig中文注释.txt" "$RAW/AspxHtml中文注释.txt" \
    2>/dev/null | sort -u > "$RAW/全部其它中文注释.txt" || true

{
  echo "生成时间: $(date -Iseconds)"
  for f in "$RAW"/*.txt; do
    [[ -f "$f" && "$(basename "$f")" != 其它类型统计.txt ]] && echo "$(basename "$f"): $(wc -l < "$f")"
  done
} | tee "$RAW/其它类型统计.txt"

echo "完成。仅写入 $RAW"
du -sh "$RAW"
