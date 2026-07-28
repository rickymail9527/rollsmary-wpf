#!/usr/bin/env bash
# 只读：从 Wcf DbConfig*.config 抽取 connection name / catalog / data source
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
CFGDIR="$ROOT/RollsMary/RollsMary.Wcf"
OUTDIR="$ROOT/docs/系统演练/清单"
mkdir -p "$OUTDIR"
OUT="$OUTDIR/多库连接名.tsv"

{
  echo -e "config_file\tname\tdata_source\tinitial_catalog"
  python3 - <<'PY' "$CFGDIR"
import re, sys
from pathlib import Path
cfgdir = Path(sys.argv[1])
for f in sorted(cfgdir.glob('[Dd][Bb]Config*.config')):
    text = f.read_text(errors='ignore')
    # split by add name=
    for m in re.finditer(
        r'<add\s+name="([^"]+)"\s+connectionString="([^"]*)"',
        text, re.I):
        name, cs = m.group(1), m.group(2)
        ds = re.search(r'Data Source=([^;]+)', cs, re.I)
        ic = re.search(r'Initial Catalog=([^;]+)', cs, re.I)
        print(f"{f.name}\t{name}\t{ds.group(1) if ds else ''}\t{ic.group(1) if ic else ''}")
PY
} > "$OUT"

echo "wrote $OUT ($(wc -l < "$OUT") lines)"
# unique catalogs summary
cut -f4 "$OUT" | sort -u | sed '/^$/d; /^initial_catalog$/d' | tee "$OUTDIR/多库Catalog一览.txt" >/dev/null
echo "catalogs -> $OUTDIR/多库Catalog一览.txt"
