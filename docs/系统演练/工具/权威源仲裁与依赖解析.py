#!/usr/bin/env python3
"""
权威源仲裁 + 全对象依赖解析（只读 · 写 docs 清单）

- 扫描多棵 SQL 源树，按规则裁决每个 Catalog/对象的权威路径
- 从权威树解析同库/跨库对象引用，产出依赖边与统计
- 可选：对照 Docker 实例 sys.sql_expression_dependencies

用法:
  python3 docs/系统演练/工具/权威源仲裁与依赖解析.py
  python3 docs/系统演练/工具/权威源仲裁与依赖解析.py --live-docker
"""
from __future__ import annotations

import argparse
import csv
import hashlib
import json
import os
import re
import subprocess
import sys
from collections import Counter, defaultdict
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
OUT_DIR = ROOT / "docs" / "系统演练" / "清单"
SIM_DIR = ROOT / "docs" / "系统演练" / "模拟"

# Catalog 逻辑名 → 权威结构源（DB-Source Control）
AUTHORITY_TREES: list[dict] = [
    {
        "catalog_key": "RollsMary",
        "live_names": ["RollsMary", "Rollsmary"],
        "authority": ROOT / "DB-Source Control" / "RollsmaryDB",
        "tier": "A_structure",
        "role": "主库结构权威（RedGate）",
    },
    {
        "catalog_key": "SUNERP",
        "live_names": ["SUNERP"],
        "authority": ROOT / "DB-Source Control" / "SunERPDB",
        "tier": "A_structure",
        "role": "场面/电投结构权威",
    },
    {
        "catalog_key": "CRM",
        "live_names": ["CRM"],
        "authority": ROOT / "DB-Source Control" / "CrmDB",
        "tier": "A_structure",
        "role": "CRM 结构权威",
    },
    {
        "catalog_key": "RollsMary_Operate",
        "live_names": ["RollsMary_Operate", "Rollex_Operate"],
        "authority": ROOT / "DB-Source Control" / "RollsMary_OperateDB",
        "tier": "A_structure",
        "role": "营运库结构权威",
    },
    {
        "catalog_key": "RollsMary_Archive",
        "live_names": ["RollsMary_Archive"],
        "authority": ROOT / "DB-Source Control" / "RollsMary_Rollsmary_ArchiveDB",
        "tier": "A_structure",
        "role": "归档表结构权威",
    },
]

# 次级 / 竞争源（仲裁时不得压过 A_structure，除非 A 缺失）
SECONDARY_TREES: list[dict] = [
    {
        "catalog_key": "RollsMary",
        "path": ROOT / "RollsMary" / "Rollex.Db",
        "tier": "B_ssdt_like",
        "role": "SSDT/分部脚本 + zData 数据包；结构次级",
        "layout": "schema_folders",
    },
    {
        "catalog_key": "RollexAcct",
        "path": ROOT / "RollsMary" / "RollexAcct.Db",
        "tier": "B_ssdt_like",
        "role": "会计库 SSDT（DB-Source Control 无对等树）",
        "layout": "ssdt_proj",
        "is_sole_structure": True,
    },
    {
        "catalog_key": "RollsMary",
        "path": ROOT / "RollsmaryDB",
        "tier": "C_orphan",
        "role": "根目录残片（仅少量 SP）",
        "layout": "flat_procs",
    },
    {
        "catalog_key": "CRM",
        "path": ROOT / "CrmDB",
        "tier": "C_orphan",
        "role": "根目录残片（非完整 CrmDB 源控）",
        "layout": "flat_procs",
    },
]

DATA_ONLY_HINTS = [
    ROOT / "RollsMary" / "Rollex.Db" / "zData",
    ROOT / "RollsMary" / "Doc" / "table_db",
    ROOT / "RollsMary" / "OP Tasks",
]

KIND_DIR = {
    "Tables": "table",
    "Views": "view",
    "Functions": "function",
    "Stored Procedures": "procedure",
    "Types": "type",
    "User Defined Types": "type",
    "Database Triggers": "db_trigger",
    "Sequences": "sequence",
    "Security": "security",
}

# 常见跨库名（大小写不敏感）
CROSS_DB = re.compile(
    r"\b("
    r"SUNERP|CRM|RollsMary_Sync|RollsMary_Operate|RollsMary_Archive|"
    r"RollexAcct|Rollex_Acct|Rollex_Operate|Rollsmary|RollsMary|"
    r"SUNERP_Warehouse|cisco_ivr"
    r")\s*\.\s*"
    r"(?:\[?(?:dbo|spa|spq|apiGet|apiSet|util|telb|arch|test|uoa)\]?\s*\.\s*)?"
    r"\[?([A-Za-z_][\w]*)\]?",
    re.I,
)

# schema.object 两段（排除关键字）
TWO_PART = re.compile(
    r"\b(dbo|spa|spq|apiGet|apiSet|util|telb|arch|test|uoa|crm)\s*\.\s*\[?([A-Za-z_][\w]*)\]?",
    re.I,
)

EXEC_CALL = re.compile(
    r"\b(?:EXEC|EXECUTE)\s+(?:@\w+\s*=\s*)?"
    r"(?:\[?(\w+)\]?\s*\.\s*)?"
    r"(?:\[?(\w+)\]?\s*\.\s*)?"
    r"\[?([A-Za-z_][\w]*)\]?",
    re.I,
)

SQL_KW = {
    "select", "from", "where", "join", "inner", "left", "right", "outer", "cross",
    "on", "and", "or", "not", "null", "as", "in", "is", "set", "into", "values",
    "insert", "update", "delete", "create", "alter", "drop", "table", "view",
    "procedure", "function", "trigger", "index", "begin", "end", "if", "else",
    "while", "return", "declare", "with", "nolock", "readuncommitted", "go",
    "grant", "deny", "revoke", "use", "exec", "execute", "cast", "convert",
    "case", "when", "then", "else", "between", "exists", "distinct", "top",
    "order", "group", "by", "having", "union", "all", "over", "partition",
}


@dataclass
class Obj:
    catalog: str
    schema: str
    name: str
    kind: str
    path: Path
    tier: str
    source_tree: str

    @property
    def key(self) -> str:
        return f"{self.catalog}|{self.schema}.{self.name}".lower()

    @property
    def short(self) -> str:
        return f"{self.schema}.{self.name}"


def file_md5(p: Path, limit: int = 2_000_000) -> str:
    h = hashlib.md5()
    with p.open("rb") as f:
        h.update(f.read(limit))
    return h.hexdigest()[:12]


def parse_redgate_name(stem: str) -> tuple[str, str]:
    """spa.ProcessLogin → (spa, ProcessLogin); dbo.mUsr → (dbo, mUsr)."""
    if "." in stem:
        sch, nam = stem.split(".", 1)
        return sch, nam
    return "dbo", stem


def iter_redgate_objects(catalog: str, base: Path, tier: str) -> list[Obj]:
    out: list[Obj] = []
    if not base.is_dir():
        return out
    tree = str(base.relative_to(ROOT))
    for kind_dir, kind in KIND_DIR.items():
        d = base / kind_dir
        if not d.is_dir():
            continue
        for p in d.rglob("*.sql"):
            stem = p.stem
            sch, nam = parse_redgate_name(stem)
            out.append(
                Obj(catalog, sch, nam, kind, p, tier, tree)
            )
    return out


def iter_schema_folder_objects(catalog: str, base: Path, tier: str) -> list[Obj]:
    """Rollex.Db: spa/Stored Procedures/ProcessLogin.sql"""
    out: list[Obj] = []
    if not base.is_dir():
        return out
    tree = str(base.relative_to(ROOT))
    skip = {"zData", "bin", "obj", "Properties"}
    for sch_dir in base.iterdir():
        if not sch_dir.is_dir() or sch_dir.name in skip or sch_dir.name.startswith("."):
            continue
        sch = sch_dir.name
        for kind_dir, kind in KIND_DIR.items():
            d = sch_dir / kind_dir
            if not d.is_dir():
                continue
            for p in d.rglob("*.sql"):
                if p.name.endswith(".sqlproj") or p.name.startswith("."):
                    continue
                out.append(Obj(catalog, sch, p.stem, kind, p, tier, tree))
        # dbo flat under dbo/
        if sch == "dbo":
            for sub in ("Tables", "Views", "Functions", "Stored Procedures"):
                pass
    return out


def iter_flat_proc_objects(catalog: str, base: Path, tier: str) -> list[Obj]:
    out: list[Obj] = []
    if not base.is_dir():
        return out
    tree = str(base.relative_to(ROOT))
    for p in base.rglob("*.sql"):
        if "Security" in p.parts:
            continue
        sch, nam = parse_redgate_name(p.stem)
        out.append(Obj(catalog, sch, nam, "procedure", p, tier, tree))
    return out


def strip_sql_noise(text: str) -> str:
    # remove block comments and line comments (rough)
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    text = re.sub(r"--.*?$", " ", text, flags=re.M)
    text = re.sub(r"'([^']|'')*'", " '' ", text)
    return text


def extract_deps(catalog: str, schema: str, name: str, sql_text: str) -> list[tuple[str, str, str, str]]:
    """
    Returns list of (to_catalog, to_schema, to_name, how)
    to_catalog may be '' for same-db ambiguous two-part refs.
    """
    text = strip_sql_noise(sql_text)
    deps: list[tuple[str, str, str, str]] = []
    seen: set[tuple[str, str, str]] = set()

    def add(cat: str, sch: str, nam: str, how: str) -> None:
        if not nam or nam.lower() in SQL_KW:
            return
        if nam.lower() == name.lower() and (not cat or cat.lower() == catalog.lower()):
            if sch.lower() == schema.lower():
                return  # self
        key = (cat.lower(), sch.lower(), nam.lower())
        if key in seen:
            return
        seen.add(key)
        deps.append((cat, sch, nam, how))

    for m in CROSS_DB.finditer(text):
        cat = m.group(1)
        nam = m.group(2)
        add(cat, "dbo", nam, "three_part")

    for m in EXEC_CALL.finditer(text):
        g1, g2, g3 = m.group(1), m.group(2), m.group(3)
        if g1 and g2 and g3:
            add(g1, g2, g3, "exec_three")
        elif g1 and g2 and not g3:
            # schema.proc
            add("", g1, g2, "exec_two")
        elif g1 and not g2:
            add("", "dbo", g1, "exec_one")
        else:
            add("", "dbo", g3 or "", "exec")

    for m in TWO_PART.finditer(text):
        sch, nam = m.group(1), m.group(2)
        add("", sch, nam, "two_part")

    return deps


def run_sqlcmd(query: str, db: str = "master") -> str:
    cmd = [
        "docker", "exec", "-i", "rollsmary-sql",
        "/opt/mssql-tools18/bin/sqlcmd",
        "-S", "localhost", "-U", "sa", "-P", "RollsMary_Str0ng!",
        "-C", "-d", db, "-W", "-s", "|", "-h", "-1", "-Q", query,
    ]
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=180)
        return p.stdout or ""
    except Exception as e:
        return f"ERR:{e}"


def live_dep_sample(limit: int = 5000) -> list[dict]:
    q = f"""
SET NOCOUNT ON;
SELECT TOP {limit}
  DB_NAME() AS db,
  OBJECT_SCHEMA_NAME(d.referencing_id) AS ref_sch,
  OBJECT_NAME(d.referencing_id) AS ref_name,
  ISNULL(d.referenced_database_name, DB_NAME()) AS dep_db,
  ISNULL(d.referenced_schema_name, 'dbo') AS dep_sch,
  d.referenced_entity_name AS dep_name,
  d.referenced_class_desc AS cls
FROM sys.sql_expression_dependencies d
WHERE d.referenced_entity_name IS NOT NULL
ORDER BY ref_name, dep_name;
"""
    out = []
    for db in ("RollsMary", "SUNERP", "CRM", "RollsMary_Operate", "RollexAcct"):
        text = run_sqlcmd(q, db)
        if text.startswith("ERR") or "Invalid" in text[:200]:
            continue
        for line in text.splitlines():
            line = line.strip()
            if not line or "|" not in line:
                continue
            parts = [x.strip() for x in line.split("|")]
            if len(parts) < 7:
                continue
            if parts[0] in ("db", "---") or parts[0].startswith("("):
                continue
            out.append({
                "db": parts[0],
                "ref_sch": parts[1],
                "ref_name": parts[2],
                "dep_db": parts[3],
                "dep_sch": parts[4],
                "dep_name": parts[5],
                "cls": parts[6],
            })
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--live-docker", action="store_true", help="also sample live SQL deps")
    ap.add_argument("--max-read-bytes", type=int, default=800_000)
    args = ap.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    SIM_DIR.mkdir(parents=True, exist_ok=True)

    # --- inventory A + secondary ---
    by_key: dict[str, list[Obj]] = defaultdict(list)
    authority_objs: list[Obj] = []

    for t in AUTHORITY_TREES:
        objs = iter_redgate_objects(t["catalog_key"], t["authority"], t["tier"])
        for o in objs:
            by_key[o.key].append(o)
            authority_objs.append(o)

    secondary_objs: list[Obj] = []
    for t in SECONDARY_TREES:
        layout = t.get("layout", "redgate")
        if layout == "schema_folders":
            objs = iter_schema_folder_objects(t["catalog_key"], t["path"], t["tier"])
        elif layout == "flat_procs":
            objs = iter_flat_proc_objects(t["catalog_key"], t["path"], t["tier"])
        elif layout == "ssdt_proj":
            # mix: try schema folders + redgate-like under root
            objs = iter_schema_folder_objects(t["catalog_key"], t["path"], t["tier"])
            if not objs:
                objs = iter_redgate_objects(t["catalog_key"], t["path"], t["tier"])
            # also walk any Stored Procedures under root schemas
            if t["path"].is_dir():
                for p in t["path"].rglob("*.sql"):
                    if "zData" in p.parts or p.suffix != ".sql":
                        continue
                    rel = p.relative_to(t["path"])
                    if len(rel.parts) >= 2:
                        sch = rel.parts[0]
                        if sch in KIND_DIR:
                            sch = "dbo"
                        kind = "procedure"
                        for kd, k in KIND_DIR.items():
                            if kd in rel.parts:
                                kind = k
                        o = Obj(t["catalog_key"], sch, p.stem, kind, p, t["tier"], str(t["path"].relative_to(ROOT)))
                        if o.key not in {x.key for x in objs}:
                            objs.append(o)
        else:
            objs = []
        for o in objs:
            by_key[o.key].append(o)
            secondary_objs.append(o)
            if t.get("is_sole_structure"):
                authority_objs.append(o)

    # --- arbitration ---
    winners: dict[str, Obj] = {}
    conflicts: list[dict] = []
    tier_rank = {"A_structure": 0, "B_ssdt_like": 1, "C_orphan": 2}

    for key, cand in by_key.items():
        cand_sorted = sorted(cand, key=lambda o: (tier_rank.get(o.tier, 9), str(o.path)))
        win = cand_sorted[0]
        # prefer A if present
        a = [c for c in cand if c.tier == "A_structure"]
        if a:
            win = sorted(a, key=lambda o: str(o.path))[0]
        elif any(c.tier == "B_ssdt_like" for c in cand):
            win = sorted([c for c in cand if c.tier == "B_ssdt_like"], key=lambda o: str(o.path))[0]
        winners[key] = win

        if len(cand) > 1:
            # compare hashes when same schema.name across trees
            hashes = {}
            for c in cand:
                try:
                    hashes[str(c.path.relative_to(ROOT))] = file_md5(c.path)
                except OSError:
                    hashes[str(c.path)] = "?"
            uniq = set(hashes.values())
            conflicts.append({
                "key": key,
                "n": len(cand),
                "winner": str(win.path.relative_to(ROOT)),
                "winner_tier": win.tier,
                "content_same": len(uniq) == 1,
                "candidates": ";".join(hashes.keys()),
            })

    # --- dependency parse on winners only ---
    edges: list[dict] = []
    edge_counter = Counter()
    cross_db_counter = Counter()
    parse_errors = 0
    read_n = 0

    for key, o in winners.items():
        if o.kind == "security":
            continue
        try:
            raw = o.path.read_text(encoding="utf-8", errors="replace")
            if len(raw) > args.max_read_bytes:
                raw = raw[: args.max_read_bytes]
            read_n += 1
            deps = extract_deps(o.catalog, o.schema, o.name, raw)
            for cat, sch, nam, how in deps:
                to_cat = cat if cat else o.catalog
                # normalize catalog names
                for t in AUTHORITY_TREES:
                    for ln in t["live_names"]:
                        if to_cat.lower() == ln.lower():
                            to_cat = t["catalog_key"]
                edges.append({
                    "from_catalog": o.catalog,
                    "from_schema": o.schema,
                    "from_name": o.name,
                    "from_kind": o.kind,
                    "to_catalog": to_cat,
                    "to_schema": sch,
                    "to_name": nam,
                    "how": how,
                    "cross_db": int(to_cat.lower() != o.catalog.lower()),
                })
                edge_counter[(o.kind, how)] += 1
                if to_cat.lower() != o.catalog.lower():
                    cross_db_counter[(o.catalog, to_cat)] += 1
        except Exception:
            parse_errors += 1

    # resolve which deps hit known objects
    known = set(winners.keys())
    resolved = 0
    unresolved = 0
    for e in edges:
        k = f"{e['to_catalog']}|{e['to_schema']}.{e['to_name']}".lower()
        k2 = f"{e['from_catalog']}|{e['to_schema']}.{e['to_name']}".lower()
        if k in known or k2 in known:
            resolved += 1
            e["resolved"] = 1
        else:
            unresolved += 1
            e["resolved"] = 0

    # --- write outputs ---
    ts = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")

    # arbitration summary CSV
    arb_path = OUT_DIR / "权威源裁决-按Catalog.tsv"
    with arb_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["catalog_key", "tier", "role", "authority_path", "object_count", "live_names"])
        for t in AUTHORITY_TREES:
            n = sum(1 for o in winners.values() if o.catalog == t["catalog_key"] and o.tier == "A_structure")
            w.writerow([
                t["catalog_key"], t["tier"], t["role"],
                str(t["authority"].relative_to(ROOT)), n,
                ",".join(t["live_names"]),
            ])
        # sole B
        n_acct = sum(1 for o in winners.values() if o.catalog == "RollexAcct")
        w.writerow([
            "RollexAcct", "B_ssdt_like", "会计库唯一结构源（无 DB-Source Control）",
            "RollsMary/RollexAcct.Db", n_acct, "RollexAcct,Rollex_Acct",
        ])

    # object inventory winners
    inv_path = OUT_DIR / "权威对象清单-winner.tsv"
    with inv_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["catalog", "schema", "name", "kind", "tier", "path"])
        for o in sorted(winners.values(), key=lambda x: (x.catalog, x.kind, x.schema, x.name)):
            w.writerow([
                o.catalog, o.schema, o.name, o.kind, o.tier,
                str(o.path.relative_to(ROOT)),
            ])

    # conflicts
    conf_path = OUT_DIR / "权威源冲突-多树同名.tsv"
    with conf_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["object_key", "n_candidates", "winner", "winner_tier", "content_same", "candidates"])
        for c in sorted(conflicts, key=lambda x: -x["n"])[:5000]:
            w.writerow([c["key"], c["n"], c["winner"], c["winner_tier"], int(c["content_same"]), c["candidates"]])

    # edges (cap large write)
    edge_path = OUT_DIR / "对象依赖边-权威树解析.tsv"
    max_edges = 200_000
    with edge_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow([
            "from_catalog", "from_schema", "from_name", "from_kind",
            "to_catalog", "to_schema", "to_name", "how", "cross_db", "resolved",
        ])
        for e in edges[:max_edges]:
            w.writerow([
                e["from_catalog"], e["from_schema"], e["from_name"], e["from_kind"],
                e["to_catalog"], e["to_schema"], e["to_name"], e["how"],
                e["cross_db"], e["resolved"],
            ])

    # cross-db matrix
    xdb_path = OUT_DIR / "跨库依赖矩阵.tsv"
    with xdb_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["from_catalog", "to_catalog", "edge_n"])
        for (a, b), n in sorted(cross_db_counter.items(), key=lambda x: -x[1]):
            w.writerow([a, b, n])

    # kind stats
    kind_c = Counter(o.kind for o in winners.values())
    cat_c = Counter(o.catalog for o in winners.values())

    live_edges = []
    if args.live_docker:
        live_edges = live_dep_sample()
        live_path = OUT_DIR / "对象依赖边-Docker-sys.sql_expression_dependencies.tsv"
        with live_path.open("w", encoding="utf-8", newline="") as f:
            w = csv.writer(f, delimiter="\t")
            w.writerow(["db", "ref_sch", "ref_name", "dep_db", "dep_sch", "dep_name", "cls"])
            for e in live_edges:
                w.writerow([e["db"], e["ref_sch"], e["ref_name"], e["dep_db"], e["dep_sch"], e["dep_name"], e["cls"]])

    # summary json
    summary = {
        "generated_at": ts,
        "winner_objects": len(winners),
        "authority_files_scanned": read_n,
        "edges": len(edges),
        "edges_written": min(len(edges), max_edges),
        "edges_resolved_to_inventory": resolved,
        "edges_unresolved": unresolved,
        "multi_tree_conflicts": len(conflicts),
        "content_identical_conflicts": sum(1 for c in conflicts if c["content_same"]),
        "content_divergent_conflicts": sum(1 for c in conflicts if not c["content_same"]),
        "parse_errors": parse_errors,
        "by_kind": dict(kind_c),
        "by_catalog": dict(cat_c),
        "cross_db_top": [
            {"from": a, "to": b, "n": n}
            for (a, b), n in sorted(cross_db_counter.items(), key=lambda x: -x[1])[:20]
        ],
        "live_docker_edges": len(live_edges),
        "outputs": {
            "arbitration": str(arb_path.relative_to(ROOT)),
            "inventory": str(inv_path.relative_to(ROOT)),
            "conflicts": str(conf_path.relative_to(ROOT)),
            "edges": str(edge_path.relative_to(ROOT)),
            "cross_db": str(xdb_path.relative_to(ROOT)),
        },
    }
    sum_path = OUT_DIR / "权威源与依赖-摘要.json"
    sum_path.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")

    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
