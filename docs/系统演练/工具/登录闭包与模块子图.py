#!/usr/bin/env python3
"""
在权威依赖边之上生成：
  1) 最小登录闭包（种子 BFS 出边 + 已知登录表）
  2) 模块子图统计（Login / Agent / Rolling / Marker / SMS）
  3) A/B 冲突抽样（路径对 · 体积 · 头 MD5）

输入：清单/对象依赖边-权威树解析.tsv · 权威对象清单-winner.tsv · 权威源冲突-多树同名.tsv
输出：清单/*闭包* · 清单/*子图* · 模拟/登录闭包与模块依赖子图.md
"""
from __future__ import annotations

import csv
import hashlib
import json
import re
from collections import Counter, defaultdict, deque
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
LIST = ROOT / "docs" / "系统演练" / "清单"
SIM = ROOT / "docs" / "系统演练" / "模拟"

EDGE = LIST / "对象依赖边-权威树解析.tsv"
INV = LIST / "权威对象清单-winner.tsv"
CONF = LIST / "权威源冲突-多树同名.tsv"

# 登录脊柱种子（权威 schema.name）
LOGIN_SEEDS = [
    ("RollsMary", "spa", "ProcessLogin"),
    ("RollsMary", "spq", "GetLoginInfo"),
    ("RollsMary", "spq", "GetRoleFunctionList"),
    ("RollsMary", "spa", "WriteTableLog"),
    ("RollsMary", "spa", "WriteErrorLog"),
    ("RollsMary", "dbo", "mUsr"),
    ("RollsMary", "dbo", "mCompany"),
    ("RollsMary", "dbo", "mCage"),
    ("RollsMary", "dbo", "mCompanyLineGrp"),
    ("RollsMary", "dbo", "mRole"),
    ("RollsMary", "dbo", "mRoleFunction"),
    ("RollsMary", "dbo", "mFunction"),
    ("RollsMary", "dbo", "mSysTable"),
    ("RollsMary", "dbo", "mChip"),
    ("RollsMary", "dbo", "mCurrency"),
    ("RollsMary", "dbo", "mSettlePeriod"),
    ("RollsMary", "dbo", "eCompShift"),
    ("RollsMary", "dbo", "mLookUp"),
    ("RollsMary", "dbo", "mDepartment"),
    ("SUNERP", "dbo", "PitShift"),
    ("SUNERP", "dbo", "fnShiftCurrEndDT"),
]

# 必含（即使边解析漏掉）
LOGIN_MUST = {
    ("RollsMary", "dbo", "mDomain"),
    ("RollsMary", "dbo", "mTeam"),
    ("RollsMary", "dbo", "eTeamMembers"),
    ("RollsMary", "dbo", "eRemoteOperation"),
    ("RollsMary", "dbo", "eTableLog"),  # often in Sync; keep as logical
}

MODULES = {
    "Login": re.compile(
        r"ProcessLogin|GetLoginInfo|GetRoleFunction|mUsr|mRole|mFunction|mSysTable|WriteTableLog|trmUsr",
        re.I,
    ),
    "Agent": re.compile(r"mAgent|Agent|户口|SetAgent|GetAgent", re.I),
    "Rolling": re.compile(r"Roll|eRoll|SetRolling|Rolling|转码", re.I),
    "Marker_IOU": re.compile(r"IOU|Marker|eSpecialIOU|借贷", re.I),
    "SMS": re.compile(r"SMS|eSMS|GetSMS|mSMS", re.I),
    "Shift_Period": re.compile(r"CompShift|SettlePeriod|PitShift|SetMthEnd|BalUpdate", re.I),
}


def nk(cat: str, sch: str, nam: str) -> str:
    return f"{cat}|{sch}.{nam}".lower()


def load_inventory() -> dict[str, dict]:
    inv = {}
    with INV.open(encoding="utf-8", errors="replace", newline="") as f:
        r = csv.DictReader(f, delimiter="\t")
        for row in r:
            k = nk(row["catalog"], row["schema"], row["name"])
            inv[k] = row
    return inv


def load_edges() -> list[dict]:
    edges = []
    with EDGE.open(encoding="utf-8", errors="replace", newline="") as f:
        r = csv.DictReader(f, delimiter="\t")
        for row in r:
            # strip CR
            row = {k: (v or "").strip() for k, v in row.items()}
            edges.append(row)
    return edges


def build_adj(edges: list[dict]):
    """outbound: from -> list of to keys; also inbound count"""
    out = defaultdict(list)
    inbound = Counter()
    for e in edges:
        fk = nk(e["from_catalog"], e["from_schema"], e["from_name"])
        tk = nk(e["to_catalog"], e["to_schema"], e["to_name"])
        out[fk].append((tk, e))
        inbound[tk] += 1
    return out, inbound


def bfs_closure(seeds: list[tuple[str, str, str]], adj, inv, max_nodes: int = 8000):
    q = deque()
    seen = set()
    for c, s, n in seeds:
        k = nk(c, s, n)
        q.append(k)
        seen.add(k)
    while q and len(seen) < max_nodes:
        cur = q.popleft()
        for tk, _ in adj.get(cur, []):
            if tk in seen:
                continue
            # only expand if target is in inventory OR is cross-db seed-ish
            if tk not in inv:
                # still record leaf external refs once
                seen.add(tk)
                continue
            seen.add(tk)
            q.append(tk)
    return seen


_SQL_NOISE = re.compile(
    r"\b(SELECT|FROM|WHERE|AND|OR|JOIN|LEFT|RIGHT|INNER|OUTER|ON|AS|SET|INTO|"
    r"UPDATE|INSERT|DELETE|VALUES|DECLARE|BEGIN|END|IF|ELSE|WHILE|RETURN|"
    r"CREATE|ALTER|DROP|TABLE|VIEW|PROC|PROCEDURE|FUNCTION|TRIGGER|INDEX|"
    r"NULL|NOT|IN|IS|EXISTS|CASE|WHEN|THEN|ELSE|END|TOP|DISTINCT|ORDER|BY|"
    r"GROUP|HAVING|UNION|ALL|WITH|NOLOCK|GO|EXEC|EXECUTE|CAST|CONVERT)\b",
    re.I,
)


def parse_sql_file_refs(path: Path, default_cat: str = "RollsMary") -> set[tuple[str, str, str]]:
    """Broader extraction from a single SP/table script."""
    if not path.is_file():
        return set()
    text = path.read_text(encoding="utf-8", errors="replace")
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    text = re.sub(r"--.*?$", " ", text, flags=re.M)
    text = re.sub(r"'([^']|'')*'", " ", text)
    found: set[tuple[str, str, str]] = set()

    for m in re.finditer(
        r"\b(SUNERP|CRM|RollsMary_Sync|RollsMary_Operate|RollsMary)\s*\.\s*"
        r"(?:\[?(\w+)\]?\s*\.\s*)?\[?([A-Za-z_][\w]*)\]?",
        text,
        re.I,
    ):
        cat, sch, nam = m.group(1), m.group(2) or "dbo", m.group(3)
        if not _SQL_NOISE.fullmatch(nam or ""):
            found.add((cat if cat.lower() != "rollsmary" else "RollsMary", sch, nam))

    for m in re.finditer(
        r"\b(?:FROM|JOIN|UPDATE|INTO|TABLE)\s+"
        r"(?:\[?(\w+)\]?\s*\.\s*)?\[?([A-Za-z_][\w]*)\]?",
        text,
        re.I,
    ):
        a, b = m.group(1), m.group(2)
        if a and b:
            if a.lower() in ("dbo", "spa", "spq", "arch", "util", "telb"):
                found.add((default_cat, a, b))
            elif a.lower() in ("sunerp", "crm"):
                found.add((a, "dbo", b))
            else:
                # bare schema-less second? treat a as name if no b-like
                found.add((default_cat, "dbo", b))
        elif b and not _SQL_NOISE.fullmatch(b):
            # FROM mUsr
            if re.match(r"^[em][A-Z]|^(m|e|fn|sp|vw)", b) or re.match(
                r"^(m|e|fn|spq|spa|vw)[A-Za-z]", b
            ):
                found.add((default_cat, "dbo", b))
            elif re.match(r"^[A-Za-z][\w]{2,}$", b) and not _SQL_NOISE.fullmatch(b):
                # heuristic: mXxx eXxx
                if b[0] in "meMEfvFV" or b.startswith(("tmp", "TMP", "#")):
                    if not b.startswith("#"):
                        found.add((default_cat, "dbo", b))

    for m in re.finditer(r"\b(?:dbo|spa|spq|arch|util)\s*\.\s*\[?([A-Za-z_][\w]*)\]?", text, re.I):
        sch = m.group(0).split(".")[0].strip()
        nam = m.group(1)
        if not _SQL_NOISE.fullmatch(nam):
            found.add((default_cat, sch, nam))

    for m in re.finditer(r"\bEXEC(?:UTE)?\s+(?:dbo\.)?(spa|spq|util)\.([A-Za-z_][\w]*)", text, re.I):
        found.add((default_cat, m.group(1), m.group(2)))

    return found


def load_login_dep_tsv() -> set[tuple[str, str, str]]:
    p = LIST / "登录依赖表.tsv"
    out: set[tuple[str, str, str]] = set()
    if not p.is_file():
        return out
    # format: spa.ProcessLogin.sql\tmUsr  (no header sometimes)
    text = p.read_text(encoding="utf-8", errors="replace")
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        # tab or multiple spaces
        if "\t" in line:
            left, right = line.split("\t", 1)
        else:
            parts = re.split(r"\s+", line, maxsplit=1)
            if len(parts) < 2:
                continue
            left, right = parts
        right = right.strip()
        if not right or right.upper() == "SUNERP":
            if right.upper() == "SUNERP":
                out.add(("SUNERP", "dbo", "PitShift"))
            continue
        # right is bare table or already name
        if "." in right:
            sch, nam = right.split(".", 1)
            out.add(("RollsMary", sch, nam))
        else:
            out.add(("RollsMary", "dbo", right))
        # left may be sp file
        stem = Path(left).stem
        if "." in stem:
            sch, nam = stem.split(".", 1)
            out.add(("RollsMary", sch, nam))
    return out


def collect_seed_file_refs(inv: dict) -> set[tuple[str, str, str]]:
    """Parse authority files for login-critical procedures."""
    found: set[tuple[str, str, str]] = set()
    names = {
        "ProcessLogin",
        "GetLoginInfo",
        "GetRoleFunctionList",
        "WriteTableLog",
        "WriteErrorLog",
        "spaGetRowID",
        "GetRowId",
    }
    for k, row in inv.items():
        if row["name"] in names or re.match(r"^trmUsr", row["name"], re.I):
            p = ROOT / row["path"]
            cat = row["catalog"]
            found |= parse_sql_file_refs(p, default_cat=cat)
            found.add((row["catalog"], row["schema"], row["name"]))
    # always parse known A paths even if name match fails
    base = ROOT / "DB-Source Control" / "RollsmaryDB" / "Stored Procedures"
    for rel in (
        "spa.ProcessLogin.sql",
        "spq.GetLoginInfo.sql",
        "spq.GetRoleFunctionList.sql",
        "spa.WriteTableLog.sql",
    ):
        found |= parse_sql_file_refs(base / rel)
    sun = ROOT / "DB-Source Control" / "SunERPDB"
    for p in sun.rglob("*fnShiftCurrEndDT*"):
        found |= parse_sql_file_refs(p, "SUNERP")
        found.add(("SUNERP", "dbo", "fnShiftCurrEndDT"))
    for p in sun.rglob("*PitShift*"):
        if "Tables" in p.parts:
            found.add(("SUNERP", "dbo", "PitShift"))
    return found


def module_stats(edges: list[dict], inv: dict):
    """Per module: nodes (name match), internal edges, cross edges, top targets"""
    report = {}
    for mod, pat in MODULES.items():
        nodes = set()
        for k, row in inv.items():
            label = f"{row['schema']}.{row['name']}"
            if pat.search(label) or pat.search(row["name"]):
                nodes.add(k)
        e_int = 0
        e_out = 0
        e_in_from_other = 0
        targets = Counter()
        sources = Counter()
        for e in edges:
            fk = nk(e["from_catalog"], e["from_schema"], e["from_name"])
            tk = nk(e["to_catalog"], e["to_schema"], e["to_name"])
            f_in = fk in nodes
            t_in = tk in nodes
            if f_in and t_in:
                e_int += 1
            elif f_in and not t_in:
                e_out += 1
                targets[f"{e['to_catalog']}.{e['to_schema']}.{e['to_name']}"] += 1
            elif t_in and not f_in:
                e_in_from_other += 1
                sources[f"{e['from_catalog']}.{e['from_schema']}.{e['from_name']}"] += 1
        report[mod] = {
            "nodes": len(nodes),
            "edges_internal": e_int,
            "edges_out": e_out,
            "edges_in_from_other": e_in_from_other,
            "top_external_targets": targets.most_common(15),
            "top_external_sources": sources.most_common(10),
            "node_keys_sample": sorted(nodes)[:30],
        }
    return report


def conflict_sample(n: int = 200) -> list[dict]:
    rows = []
    with CONF.open(encoding="utf-8", errors="replace", newline="") as f:
        r = csv.DictReader(f, delimiter="\t")
        for i, row in enumerate(r):
            if i >= n:
                break
            cands = (row.get("candidates") or "").split(";")
            paths = [ROOT / c.strip() for c in cands if c.strip()]
            sizes = []
            md5s = []
            for p in paths[:4]:
                if p.is_file():
                    st = p.stat().st_size
                    sizes.append(st)
                    with p.open("rb") as fh:
                        data = fh.read(500_000)
                    md5s.append(hashlib.md5(data).hexdigest()[:10])
                else:
                    sizes.append(-1)
                    md5s.append("missing")
            rows.append({
                "key": row.get("object_key", ""),
                "n": row.get("n_candidates", ""),
                "winner": row.get("winner", ""),
                "sizes": sizes,
                "md5_heads": md5s,
                "same_md5": len(set(md5s)) == 1 and "missing" not in md5s,
            })
    return rows


def main() -> int:
    inv = load_inventory()
    edges = load_edges()
    adj, inbound = build_adj(edges)

    # expand seeds with inventory matches for GetLogin* variants
    seeds = list(LOGIN_SEEDS)
    for k, row in inv.items():
        name = row["name"]
        if name in ("ProcessLogin", "GetLoginInfo", "GetRoleFunctionList", "WriteTableLog"):
            seeds.append((row["catalog"], row["schema"], row["name"]))
        if re.search(r"^trmUsr", name, re.I):
            seeds.append((row["catalog"], row["schema"], row["name"]))

    # direct parse + legacy login dep tsv
    file_refs = collect_seed_file_refs(inv)
    legacy = load_login_dep_tsv()
    for t in file_refs | legacy | LOGIN_MUST:
        seeds.append(t)

    # unique seeds
    seed_set = []
    seen_s = set()
    for t in seeds:
        c, s, n = t[0], t[1], t[2]
        # normalize catalog
        if c.lower() == "rollsmary":
            c = "RollsMary"
        k = nk(c, s, n)
        if k not in seen_s:
            seen_s.add(k)
            seed_set.append((c, s, n))

    closure = bfs_closure(seed_set, adj, inv)
    for c, s, n in seed_set:
        closure.add(nk(c, s, n))
    for c, s, n in LOGIN_MUST | file_refs | legacy:
        cat = "RollsMary" if c.lower() == "rollsmary" else c
        closure.add(nk(cat, s, n))
    # 2nd hop: for every inventory member already in closure, add its outbound
    extra = set()
    for k in list(closure):
        if k not in inv:
            continue
        for tk, _ in adj.get(k, []):
            extra.add(tk)
    closure |= extra

    # classify closure members
    closure_rows = []
    missing_inv = 0
    by_cat = Counter()
    by_kind = Counter()
    for k in sorted(closure):
        if k in inv:
            row = inv[k]
            by_cat[row["catalog"]] += 1
            by_kind[row["kind"]] += 1
            closure_rows.append({
                "catalog": row["catalog"],
                "schema": row["schema"],
                "name": row["name"],
                "kind": row["kind"],
                "path": row["path"],
                "inbound_refs": inbound.get(k, 0),
                "in_inventory": 1,
            })
        else:
            missing_inv += 1
            # parse key
            try:
                cat, rest = k.split("|", 1)
                sch, nam = rest.split(".", 1)
            except ValueError:
                cat, sch, nam = "?", "?", k
            closure_rows.append({
                "catalog": cat,
                "schema": sch,
                "name": nam,
                "kind": "external_or_unresolved",
                "path": "",
                "inbound_refs": inbound.get(k, 0),
                "in_inventory": 0,
            })

    # write closure
    cl_path = LIST / "最小登录闭包-对象.tsv"
    with cl_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(
            f,
            fieldnames=["catalog", "schema", "name", "kind", "inbound_refs", "in_inventory", "path"],
            delimiter="\t",
        )
        w.writeheader()
        for r in sorted(closure_rows, key=lambda x: (-x["inbound_refs"], x["catalog"], x["name"])):
            w.writerow(r)

    # minimal deploy list: only inventory + structure kinds
    deploy = [
        r for r in closure_rows
        if r["in_inventory"] and r["kind"] in ("table", "view", "function", "procedure", "type", "db_trigger")
    ]
    dep_path = LIST / "最小登录闭包-部署序建议.tsv"
    kind_order = {"type": 0, "table": 1, "function": 2, "view": 3, "procedure": 4, "db_trigger": 5}
    deploy.sort(key=lambda r: (kind_order.get(r["kind"], 9), r["catalog"] != "RollsMary", r["catalog"], r["name"]))
    with dep_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(
            f,
            fieldnames=["order", "catalog", "schema", "name", "kind", "path"],
            delimiter="\t",
        )
        w.writeheader()
        for i, r in enumerate(deploy, 1):
            w.writerow({
                "order": i,
                "catalog": r["catalog"],
                "schema": r["schema"],
                "name": r["name"],
                "kind": r["kind"],
                "path": r["path"],
            })

    mods = module_stats(edges, inv)
    mod_path = LIST / "模块依赖子图-摘要.tsv"
    with mod_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["module", "nodes", "edges_internal", "edges_out", "edges_in_from_other", "top_ext_target", "top_ext_target_n"])
        for mod, st in mods.items():
            top = st["top_external_targets"][0] if st["top_external_targets"] else ("", 0)
            w.writerow([mod, st["nodes"], st["edges_internal"], st["edges_out"], st["edges_in_from_other"], top[0], top[1]])

    # per-module top targets detail json-ish tsv
    mod_det = LIST / "模块依赖子图-外部目标TOP.tsv"
    with mod_det.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["module", "rank", "target", "edge_n"])
        for mod, st in mods.items():
            for i, (t, n) in enumerate(st["top_external_targets"], 1):
                w.writerow([mod, i, t, n])

    confs = conflict_sample(300)
    same = sum(1 for c in confs if c["same_md5"])
    conf_path = LIST / "权威冲突-抽样MD5.tsv"
    with conf_path.open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["object_key", "n_candidates", "winner", "same_md5_head", "sizes", "md5_heads"])
        for c in confs:
            w.writerow([
                c["key"], c["n"], c["winner"], int(c["same_md5"]),
                ",".join(map(str, c["sizes"])),
                ",".join(c["md5_heads"]),
            ])

    # markdown report
    ts = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    inv_n = sum(1 for r in closure_rows if r["in_inventory"])
    lines = []
    lines.append("# 最小登录闭包与模块依赖子图（0056）\n")
    lines.append(f"> 生成：{ts} · 工具 `工具/登录闭包与模块子图.py`  \n")
    lines.append("> 输入：0055 权威依赖边 / winner 清单  \n")
    lines.append("> 约束：只读 docs 清单；不改业务源码\n\n---\n\n")
    lines.append("## 1. 最小登录闭包\n\n")
    lines.append("### 1.1 种子\n\n")
    lines.append("| Catalog | 对象 |\n|---------|------|\n")
    for c, s, n in seed_set[:25]:
        lines.append(f"| {c} | {s}.{n} |\n")
    if len(seed_set) > 25:
        lines.append(f"| … | 共 {len(seed_set)} 种子（含 trmUsr* / 变体） |\n")
    lines.append("\n### 1.2 BFS 结果\n\n")
    lines.append("| 指标 | 值 |\n|------|---:|\n")
    lines.append(f"| 闭包节点（含未入库引用） | **{len(closure)}** |\n")
    lines.append(f"| 其中权威库存对象 | **{inv_n}** |\n")
    lines.append(f"| 外部/未解析叶 | {missing_inv} |\n")
    lines.append(f"| 可部署结构对象（建议序） | **{len(deploy)}** |\n\n")
    lines.append("按 Catalog（库存）：\n\n| Catalog | n |\n|---------|--:|\n")
    for cat, n in by_cat.most_common():
        lines.append(f"| {cat} | {n} |\n")
    lines.append("\n按 kind：\n\n| kind | n |\n|------|--:|\n")
    for k, n in by_kind.most_common():
        lines.append(f"| {k} | {n} |\n")
    lines.append("\n**清单：**\n")
    lines.append("- `清单/最小登录闭包-对象.tsv` — 全闭包（按 inbound 排序）\n")
    lines.append("- `清单/最小登录闭包-部署序建议.tsv` — type→table→fn→view→proc\n\n")
    lines.append("### 1.3 用法\n\n")
    lines.append("```text\n")
    lines.append("干净库最小登录：\n")
    lines.append("  1) 按部署序建议部署闭包内对象（多轮消化依赖）\n")
    lines.append("  2) 必建 SUNERP 最小（PitShift / fnShiftCurrEndDT）\n")
    lines.append("  3) 必建 RollsMary_Sync.eTableLog（运行时，非本闭包文件）\n")
    lines.append("  4) 再灌 docs 种子（场馆/Usr/Chip…）\n")
    lines.append("```\n\n")
    lines.append("闭包 **不是** 全库；缺 mAgent 世界仍 L5 空。\n\n---\n\n")
    lines.append("## 2. 模块依赖子图\n\n")
    lines.append("| 模块 | 节点 | 内部边 | 出边 | 他模入边 | 最大外部目标 |\n|------|-----:|-------:|-----:|---------:|--------------|\n")
    for mod, st in mods.items():
        top = st["top_external_targets"][0] if st["top_external_targets"] else ("—", 0)
        lines.append(
            f"| {mod} | {st['nodes']} | {st['edges_internal']} | {st['edges_out']} | "
            f"{st['edges_in_from_other']} | `{top[0]}` ×{top[1]} |\n"
        )
    lines.append("\n### 2.1 解读\n\n")
    lines.append("| 模块 | 要点 |\n|------|------|\n")
    lines.append("| **Agent** | 节点多、出边指向公司/线组/流水；**mAgent 空则半盘 E1** |\n")
    lines.append("| **Rolling** | 强绑 eRoll* / 公司期；与 Agent 交叉 |\n")
    lines.append("| **Login** | 闭包已覆盖；出边含 SUNERP |\n")
    lines.append("| **SMS** | 读 eSMS + 可三方 SUNERP.SMS；与业务发送组脱钩 |\n")
    lines.append("| **Marker_IOU** | eIOU* 枢纽；无事实表则报表体空 |\n\n")
    lines.append("详情：`清单/模块依赖子图-摘要.tsv` · `模块依赖子图-外部目标TOP.tsv`\n\n---\n\n")
    lines.append("## 3. A/B 冲突抽样（前 300 组）\n\n")
    lines.append(f"| 抽样 | same head-MD5 | 分叉/不可比 |\n|------|--------------:|------------:|\n")
    lines.append(f"| 300 | **{same}** | **{300 - same}** |\n\n")
    lines.append("结论：权威树与 `Rollex.Db` 同名对象 **普遍内容不一致**（格式或版本），")
    lines.append("**部署与 diff 必须以 A（DB-Source Control）为准**。\n\n")
    lines.append("`清单/权威冲突-抽样MD5.tsv`\n\n---\n\n")
    lines.append("## 4. 与 0055 关系\n\n")
    lines.append("| 0055 | 0056 |\n|------|------|\n")
    lines.append("| 全库 winner + 全边 | 登录闭包切片 |\n")
    lines.append("| 跨库矩阵 | 模块子图外部目标 |\n")
    lines.append("| 冲突列表 | MD5 抽样证实分叉 |\n\n")
    lines.append("复跑：`python3 docs/系统演练/工具/登录闭包与模块子图.py`\n")

    md_path = SIM / "登录闭包与模块依赖子图.md"
    md_path.write_text("".join(lines), encoding="utf-8")

    summary = {
        "closure_nodes": len(closure),
        "closure_in_inventory": inv_n,
        "deploy_objects": len(deploy),
        "seeds": len(seed_set),
        "by_catalog": dict(by_cat),
        "by_kind": dict(by_kind),
        "modules": {m: {k: st[k] for k in ("nodes", "edges_internal", "edges_out", "edges_in_from_other")} for m, st in mods.items()},
        "conflict_sample_same_md5": same,
        "outputs": [str(p.relative_to(ROOT)) for p in (cl_path, dep_path, mod_path, mod_det, conf_path, md_path)],
    }
    (LIST / "登录闭包与模块子图-摘要.json").write_text(
        json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(json.dumps(summary, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
