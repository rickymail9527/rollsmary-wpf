#!/usr/bin/env python3
"""Generate docs/项目全景/inventory.csv + inventory-summary.md from current tree."""
from pathlib import Path
import csv, re, subprocess
from collections import Counter

def main():
    root = Path(__file__).resolve().parents[1]
    rows = []
    for p in sorted((root / 'RollsMary').rglob('*.csproj')):
        rel = str(p.relative_to(root)).replace('\\', '/')
        text = p.read_text(errors='ignore')
        tfs = re.findall(r'<TargetFramework(?:Version)?>([^<]+)</TargetFramework(?:Version)?>', text)
        tf = tfs[0] if tfs else ''
        if not tf:
            tfs = re.findall(r'<TargetFrameworks>([^<]+)</TargetFrameworks>', text)
            tf = tfs[0] if tfs else ''
        asm = re.search(r'<AssemblyName>([^<]+)</AssemblyName>', text)
        outtype = re.search(r'<OutputType>([^<]+)</OutputType>', text)
        guids = re.findall(r'<ProjectGuid>\{?([^}<]+)\}?</ProjectGuid>', text)
        name = p.stem
        low = name.lower()
        if 'test' in low:
            cat = 'test'
        elif 'wcf' in low:
            cat = 'wcf'
        elif 'webapi' in low or low.startswith('rollsmary.web'):
            cat = 'webapi'
        elif 'core' in low and 'web' not in low:
            cat = 'client-core'
        elif low.startswith('crm'):
            cat = 'crm'
        elif 'queue' in low or 'signalr' in low:
            cat = 'sidecar'
        elif 'report' in low:
            cat = 'report'
        elif any(x in low for x in ['agent', 'marker', 'rolling', 'store', 'settle', 'expense', 'place', 'operate', 'master', 'bplay', 'foreign', 'poker', 'telebet']):
            cat = 'business-dll'
        else:
            cat = 'other'
        rows.append({
            'path': rel, 'name': name,
            'assembly': asm.group(1) if asm else name,
            'target_framework': tf,
            'output_type': outtype.group(1) if outtype else '',
            'project_guid': guids[0] if guids else '',
            'category': cat, 'size_bytes': p.stat().st_size,
        })
    out = root / 'docs/项目全景/inventory.csv'
    out.parent.mkdir(parents=True, exist_ok=True)
    with out.open('w', newline='', encoding='utf-8') as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader(); w.writerows(rows)
    head = subprocess.check_output(['git', 'rev-parse', '--short', 'HEAD'], cwd=root, text=True).strip()
    branch = subprocess.check_output(['git', 'rev-parse', '--abbrev-ref', 'HEAD'], cwd=root, text=True).strip()
    def sln_refs(name):
        p = root / 'RollsMary' / name
        if not p.exists():
            return set()
        return set(re.findall(r'Project\("[^"]+"\)\s*=\s*"[^"]+",\s*"([^"]+\.csproj)"', p.read_text(errors='ignore')))
    main_refs, jen_refs = sln_refs('RollsMary.sln'), sln_refs('RollsMary-Jenkins.sln')
    c = Counter(r['category'] for r in rows)
    tf = Counter(r['target_framework'] or '(empty)' for r in rows)
    md = root / 'docs/项目全景/inventory-summary.md'
    lines = [
        '# 项目 inventory 摘要', '',
        f'> 生成：`{branch}` @ `{head}` · `python3 scripts/generate-inventory.py`',
        f'> 明细：`docs/项目全景/inventory.csv`', '',
        '| 指标 | 值 |', '|------|-----|',
        f'| csproj | **{len(rows)}** |',
        f'| RollsMary.sln | {len(main_refs)} |',
        f'| Jenkins.sln | {len(jen_refs)} |',
        f'| 主−Jenkins | {len(main_refs - jen_refs)} |', '',
        '## 按类别', '', '| category | count |', '|----------|------:|',
    ]
    for k, v in c.most_common():
        lines.append(f'| {k} | {v} |')
    lines += ['', '## 按 TargetFramework', '', '| TF | count |', '|----|------:|']
    for k, v in tf.most_common():
        lines.append(f'| `{k}` | {v} |')
    lines += ['', '## Jenkins 未收录', '']
    for m in sorted(main_refs - jen_refs):
        lines.append(f'- `{m}`')
    md.write_text('\n'.join(lines) + '\n', encoding='utf-8')
    print(f'projects={len(rows)} main={len(main_refs)} jenkins={len(jen_refs)} gap={len(main_refs-jen_refs)}')

if __name__ == '__main__':
    main()
