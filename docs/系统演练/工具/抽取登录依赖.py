#!/usr/bin/env python3
"""只读：从 ProcessLogin / GetLoginInfo 抽表名依赖，写入 清单/与 模拟/"""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT_DIR = Path(__file__).resolve().parents[1]
DB = ROOT / "DB-Source Control" / "RollsmaryDB"

FILES = [
    DB / "Stored Procedures" / "spa.ProcessLogin.sql",
    DB / "Stored Procedures" / "spq.GetLoginInfo.sql",
    DB / "Stored Procedures" / "dbo.spqGetLoginInfo.sql",
]

# 粗提取 FROM/JOIN/UPDATE/INTO 后的对象名
PAT = re.compile(
    r"\b(?:FROM|JOIN|UPDATE|INTO|APPLY)\s+(?:dbo\.)?(\[?[A-Za-z_][\w]*\]?\.?\[?[A-Za-z_][\w]*\]?|\[[A-Za-z_][\w]*\]|[A-Za-z_][\w]*)",
    re.I,
)
# 简化：抓 dbo.xxx 或 裸表名在 FROM/JOIN 后
PAT2 = re.compile(
    r"\b(?:FROM|JOIN|UPDATE)\s+(?:dbo\.)?([A-Za-z_][\w]*)",
    re.I,
)

SKIP = {
    "IF",
    "EXISTS",
    "TOP",
    "SELECT",
    "SET",
    "WHERE",
    "AND",
    "OR",
    "ON",
    "AS",
    "INNER",
    "LEFT",
    "RIGHT",
    "OUTER",
    "CROSS",
    "THE",
    "CASE",
    "WHEN",
    "THEN",
    "ELSE",
    "END",
    "NOT",
    "NULL",
    "INTO",
    "VALUES",
}


def extract_tables(text: str) -> set[str]:
    found: set[str] = set()
    for m in PAT2.finditer(text):
        name = m.group(1)
        if name.upper() in SKIP:
            continue
        if name.startswith("@"):
            continue
        # temp tables
        if name.startswith("#"):
            found.add(name)
            continue
        found.add(name)
    return found


def main() -> None:
    list_dir = OUT_DIR / "清单"
    sim_dir = OUT_DIR / "模拟"
    list_dir.mkdir(parents=True, exist_ok=True)
    sim_dir.mkdir(parents=True, exist_ok=True)

    all_rows = []
    sim_lines = [
        "# 登录链依赖模拟（静态抽取，非执行）",
        "",
        "> 由工具自动生成。表名来自 FROM/JOIN/UPDATE 启发式，可能有噪音。",
        "",
    ]

    for fp in FILES:
        if not fp.exists():
            sim_lines.append(f"## MISSING {fp.name}\n")
            continue
        text = fp.read_text(encoding="utf-8", errors="replace")
        tables = sorted(extract_tables(text), key=str.lower)
        rel = fp.relative_to(ROOT)
        sim_lines.append(f"## {fp.name}")
        sim_lines.append(f"- 路径: `{rel}`")
        sim_lines.append(f"- 抽取表/对象数: {len(tables)}")
        sim_lines.append("")
        sim_lines.append("| 对象 |")
        sim_lines.append("|------|")
        for t in tables:
            sim_lines.append(f"| `{t}` |")
            all_rows.append(f"{fp.name}\t{t}")
        sim_lines.append("")

    # 合并唯一持久表（排除 #temp）
    durable = sorted(
        {r.split("\t", 1)[1] for r in all_rows if not r.split("\t", 1)[1].startswith("#")},
        key=str.lower,
    )
    sim_lines.append("## 合并：疑似持久对象（去重）")
    sim_lines.append("")
    for t in durable:
        # 标出登录关键
        flag = ""
        if t.lower() in {
            "musr",
            "mcompany",
            "mcage",
            "mcompanylinegrp",
            "ecompshift",
            "msystable",
            "mcurrency",
            "mlookup",
            "mdomain",
            "mchip",
        }:
            flag = " **← 登录/上下文关键**"
        sim_lines.append(f"- `{t}`{flag}")

    sim_lines.append("")
    sim_lines.append("## 空库推演")
    sim_lines.append("")
    sim_lines.append("| 对象空 | 现象 |")
    sim_lines.append("|--------|------|")
    sim_lines.append("| mUsr | ProcessLogin 失败 / 无用户 |")
    sim_lines.append("| mCompanyLineGrp + 用户有 LineGrp | 登录候选被清空 |")
    sim_lines.append("| mCompany / mCage | GetLoginInfo 名称/厅柜空 |")
    sim_lines.append("| eCompShift | 日期班次空，列表易被滤成 0 |")
    sim_lines.append("| 业务表 | 能登录仍无演示列表 |")

    (sim_dir / "登录链-依赖表.md").write_text("\n".join(sim_lines) + "\n", encoding="utf-8")
    (list_dir / "登录依赖表.tsv").write_text("\n".join(all_rows) + "\n", encoding="utf-8")
    print(f"Wrote {sim_dir / '登录链-依赖表.md'}")
    print(f"Wrote {list_dir / '登录依赖表.tsv'} ({len(all_rows)} rows)")


if __name__ == "__main__":
    main()
