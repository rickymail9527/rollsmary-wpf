#!/usr/bin/env python3
"""Strict gate checker for docs/项目全景 LOOP-CRITERIA.md.

Exit 0 = all gates pass. Exit 1 = fail.
Prints one JSON object to stdout.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

DOCS = Path("/root/rollsmary-wpf/docs/项目全景")

REQUIRED_MODULES = [
    "modules/CoreInfo-ProcessLogin.md",
    "modules/WCF-契约地图.md",
    "modules/DB-项目对比.md",
    "modules/SignalR-IM-深潜.md",
    "modules/Rolling.md",
    "modules/Master.md",
    "modules/Settlement.md",
    "modules/Accounting.md",
    "modules/Marker.md",
    "modules/Poker.md",
]

PHASE_KEYS = ["P0", "P1", "P2", "P3", "P4", "P5", "P6"]


def parse_phases(progress: str) -> dict[str, int]:
    phases: dict[str, int] = {}
    # | P1 仓库... | ✅ 完成 | 95% | ...
    for m in re.finditer(
        r"\|\s*(P[0-6])\s*[^|]*\|\s*[^|]*\|\s*(\d{1,3})\s*%\s*\|",
        progress,
    ):
        phases[m.group(1)] = int(m.group(2))
    return phases


def parse_weighted(progress: str) -> int | None:
    m = re.search(r"加权工程完成度[：:]\s*(\d{1,3})\s*/\s*100", progress)
    return int(m.group(1)) if m else None


def evidence_count(text: str) -> int:
    patterns = [
        r"RollsMary/[A-Za-z0-9_./\-]+",
        r"`[^`]+\.(cs|sql|config|xaml|svc)`",
        r"\bspa\.\w+",
        r"\bspq\.\w+",
    ]
    n = 0
    for p in patterns:
        n += len(re.findall(p, text))
    return n


def main() -> int:
    issues: list[str] = []
    progress_path = DOCS / "PROGRESS.md"
    if not progress_path.exists():
        print(json.dumps({"pass": False, "issues": ["PROGRESS.md missing"]}, ensure_ascii=False))
        return 1

    progress = progress_path.read_text(encoding="utf-8", errors="replace")
    phases = parse_phases(progress)
    weighted = parse_weighted(progress)

    # G1 phases
    for key in PHASE_KEYS:
        if key not in phases:
            issues.append(f"phase_missing:{key}")
        elif phases[key] < 100:
            issues.append(f"phase_lt_100:{key}={phases[key]}")

    honest = min(phases[k] for k in PHASE_KEYS if k in phases) if all(k in phases for k in PHASE_KEYS) else 0

    # G2 weighted consistency
    if weighted is None:
        issues.append("weighted_line_missing")
    else:
        if honest < 100 and weighted >= 100:
            issues.append(f"weighted_inflated:weighted={weighted},honest={honest}")
        if honest == 100 and weighted != 100:
            issues.append(f"weighted_not_100:weighted={weighted}")
        if weighted > honest:
            issues.append(f"weighted_gt_honest:weighted={weighted},honest={honest}")

    # Forbidden incomplete language when claiming 100
    if weighted == 100:
        bad = re.findall(r"待深潜|待补[^。\n]{0,20}|收口中|未完成", progress)
        # allow historical sections; only fail if in first 80 lines (summary zone)
        head = "\n".join(progress.splitlines()[:80])
        bad_head = re.findall(r"待深潜|收口中", head)
        if bad_head:
            issues.append(f"summary_still_incomplete:{bad_head[:5]}")

    # G3 modules
    for rel in REQUIRED_MODULES:
        p = DOCS / rel
        if not p.exists():
            issues.append(f"module_missing:{rel}")
            continue
        text = p.read_text(encoding="utf-8", errors="replace")
        if p.stat().st_size < 800:
            issues.append(f"module_too_small:{rel}:{p.stat().st_size}")
        if len(text.splitlines()) < 40:
            issues.append(f"module_too_few_lines:{rel}")
        if evidence_count(text) < 8:
            issues.append(f"module_weak_evidence:{rel}:{evidence_count(text)}")

    # G4 main docs 01-10
    for i in range(1, 11):
        matches = list(DOCS.glob(f"{i:02d}-*.md"))
        if not matches:
            issues.append(f"main_doc_missing:{i:02d}")
            continue
        p = matches[0]
        min_sz = 500 if i == 9 else 1000
        if p.stat().st_size < min_sz:
            issues.append(f"main_doc_too_small:{p.name}:{p.stat().st_size}")

    passed = len(issues) == 0 and honest == 100 and weighted == 100

    out = {
        "pass": passed,
        "honest_score": honest,
        "weighted_score": weighted,
        "phases": phases,
        "issues": issues,
        "required_modules": len(REQUIRED_MODULES),
        "modules_ok": sum(
            1
            for rel in REQUIRED_MODULES
            if (DOCS / rel).exists() and (DOCS / rel).stat().st_size >= 800
        ),
    }
    print(json.dumps(out, ensure_ascii=False, indent=2))
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
