#!/usr/bin/env python3
"""
编译循环演习（Linux 静态 / Windows 可对照）

- 解析 sln + csproj 依赖图
- 检查 ProjectReference 目标是否存在
- 检查 HintPath / packages.config 对应包是否在 packages/
- 输出最小 Core / Wcf 构建顺序
- 检测本机是否具备 msbuild/dotnet（通常 Linux 无法编 net46 WPF）

只写 docs/系统演练/清单 与 循环日志；不修改业务源码。
"""
from __future__ import annotations

import os
import platform
import re
import shutil
import subprocess
import sys
from collections import defaultdict, deque
from datetime import datetime, timezone
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
ROLLS = REPO / "RollsMary"
OUT_DIR = REPO / "docs" / "系统演练" / "清单"
LOG_DIR = REPO / "docs" / "系统演练" / "循环日志"
OUT_DIR.mkdir(parents=True, exist_ok=True)
LOG_DIR.mkdir(parents=True, exist_ok=True)

NOW = datetime.now(timezone.utc).astimezone().isoformat(timespec="seconds")


def read_text(p: Path) -> str:
    return p.read_text(encoding="utf-8", errors="ignore")


def parse_sln(sln: Path) -> list[tuple[str, Path]]:
    """Return list of (name, csproj path absolute)."""
    if not sln.exists():
        return []
    text = read_text(sln)
    out = []
    for m in re.finditer(
        r'Project\("[^"]+"\)\s*=\s*"([^"]+)",\s*"([^"]+\.csproj)"',
        text,
        re.I,
    ):
        name, rel = m.group(1), m.group(2).replace("\\", "/")
        path = (sln.parent / rel).resolve()
        out.append((name, path))
    return out


def parse_csproj(csproj: Path) -> dict:
    if not csproj.exists():
        return {"exists": False, "path": csproj}
    t = read_text(csproj)
    tf = re.search(r"<TargetFrameworkVersion>([^<]+)</TargetFrameworkVersion>", t)
    tfm = re.search(r"<TargetFramework>([^<]+)</TargetFramework>", t)
    proj_refs = []
    for m in re.finditer(r'<ProjectReference\s+Include="([^"]+)"', t):
        rel = m.group(1).replace("\\", "/")
        proj_refs.append((csproj.parent / rel).resolve())
    hints = re.findall(r"<HintPath>([^<]+)</HintPath>", t)
    packages = []
    pc = csproj.parent / "packages.config"
    if pc.exists():
        packages = re.findall(r'id="([^"]+)"[^>]*version="([^"]+)"', read_text(pc))
        if not packages:
            packages = [(i, "?") for i in re.findall(r'id="([^"]+)"', read_text(pc))]
    return {
        "exists": True,
        "path": csproj,
        "tf": (tf.group(1) if tf else None) or (tfm.group(1) if tfm else "?"),
        "proj_refs": proj_refs,
        "hints": hints,
        "packages": packages,
    }


def topo_order(roots: list[Path], graph: dict[Path, list[Path]]) -> list[Path]:
    """Roots first expand all deps; return build order (deps before dependents)."""
    need: set[Path] = set()
    stack = list(roots)
    while stack:
        n = stack.pop()
        if n in need:
            continue
        need.add(n)
        for d in graph.get(n, []):
            if d not in need:
                stack.append(d)
    # Kahn on subgraph
    indeg = {n: 0 for n in need}
    for n in need:
        for d in graph.get(n, []):
            if d in need:
                # edge d -> n means d must build before n: count indeg of n
                indeg[n] = indeg.get(n, 0) + 0  # noqa structure
    # redefine: edge dep -> node
    children = defaultdict(list)
    indeg = {n: 0 for n in need}
    for n in need:
        for dep in graph.get(n, []):
            if dep in need:
                children[dep].append(n)
                indeg[n] += 1
    q = deque([n for n in need if indeg[n] == 0])
    order = []
    while q:
        n = q.popleft()
        order.append(n)
        for c in children[n]:
            indeg[c] -= 1
            if indeg[c] == 0:
                q.append(c)
    if len(order) != len(need):
        # cycle or missing — append remaining
        for n in need:
            if n not in order:
                order.append(n)
    return order


def which_tools() -> dict[str, str | None]:
    names = ["msbuild", "MSBuild.exe", "dotnet", "nuget", "mono", "xbuild", "csc"]
    return {n: shutil.which(n) for n in names}


def main() -> int:
    lines: list[str] = []
    def log(s: str = "") -> None:
        lines.append(s)
        print(s)

    log(f"# 编译循环演习报告")
    log(f"# 生成: {NOW}")
    log(f"# 主机: {platform.platform()}")
    log(f"# python: {sys.version.split()[0]}")
    log()

    tools = which_tools()
    log("## 1. 本机编译工具")
    for k, v in tools.items():
        log(f"- {k}: {v or 'NOT FOUND'}")
    can_net46 = bool(tools.get("msbuild") or tools.get("MSBuild.exe"))
    log(f"- 判定可编 net46 WPF: {'YES' if can_net46 else 'NO (expected on Linux)'}")
    log()

    slns = {
        "full": ROLLS / "RollsMary.sln",
        "wcf_jenkins": ROLLS / "RollsMary-wcf-Jenkins.sln",
        "jenkins": ROLLS / "RollsMary-Jenkins.sln",
    }
    log("## 2. 解决方案")
    sln_projects: dict[str, list[tuple[str, Path]]] = {}
    for key, sln in slns.items():
        projs = parse_sln(sln)
        sln_projects[key] = projs
        missing = [str(p) for _, p in projs if not p.exists()]
        log(f"- {sln.name}: projects={len(projs)} missing_csproj={len(missing)}")
        for m in missing[:10]:
            log(f"  MISSING {m}")
    log()

    # Parse all csproj under RollsMary
    all_csproj = list(ROLLS.rglob("*.csproj"))
    graph: dict[Path, list[Path]] = {}
    meta: dict[Path, dict] = {}
    broken_refs = []
    tf_hist: dict[str, int] = defaultdict(int)
    for cp in all_csproj:
        info = parse_csproj(cp)
        meta[cp.resolve()] = info
        if not info["exists"]:
            continue
        tf_hist[str(info["tf"])] += 1
        refs = []
        for pr in info["proj_refs"]:
            if not pr.exists():
                broken_refs.append((cp, pr))
            refs.append(pr)
        graph[cp.resolve()] = refs

    log("## 3. 工程规模")
    log(f"- csproj 文件数: {len(all_csproj)}")
    log(f"- TargetFramework 分布: {dict(sorted(tf_hist.items(), key=lambda x: -x[1]))}")
    log(f"- 断裂 ProjectReference: {len(broken_refs)}")
    for src, dst in broken_refs[:20]:
        log(f"  BROKEN {src.relative_to(REPO)} -> {dst}")
    log()

    # packages
    packages_root = ROLLS / "packages"
    log("## 4. NuGet / HintPath")
    log(f"- packages/ 目录存在: {packages_root.is_dir()}")
    if packages_root.is_dir():
        log(f"- packages/ 子目录数: {sum(1 for _ in packages_root.iterdir())}")
    else:
        log("- 警告: 未 restore，本地 HintPath 大量会 MISSING（Windows 需 nuget restore）")

    missing_hints = 0
    missing_pkg_cfg = 0
    hint_checked = 0
    for cp, info in meta.items():
        if not info.get("exists"):
            continue
        for h in info.get("hints", []):
            hint_checked += 1
            # HintPath often ..\packages\...
            hp = (cp.parent / h.replace("\\", "/")).resolve()
            if not hp.exists():
                missing_hints += 1
        for pid, ver in info.get("packages", []):
            if not packages_root.is_dir():
                missing_pkg_cfg += 1
                continue
            # folder name id.version approximate
            candidates = list(packages_root.glob(f"{pid}.*"))
            if not candidates:
                missing_pkg_cfg += 1
    log(f"- HintPath 条目检查: {hint_checked}, missing_files: {missing_hints}")
    log(f"- packages.config 包缺目录估计: {missing_pkg_cfg}")
    log()

    # Minimal chains
    core = (ROLLS / "RollsMary.Core" / "RollsMary.Core.csproj").resolve()
    wcf = (ROLLS / "RollsMary.Wcf" / "RollsMary.Wcf.csproj").resolve()
    data = (ROLLS / "RollsMary.Data" / "RollsMary.Data.csproj").resolve()
    share = (ROLLS / "RollsMary.Share" / "RollsMary.Share.csproj").resolve()

    log("## 5. 最小构建链（依赖先于被依赖）")
    for label, root in [("Core 客户端", core), ("Wcf 服务", wcf)]:
        if not root.exists():
            log(f"- {label}: MISSING {root}")
            continue
        order = topo_order([root], graph)
        log(f"- {label}: {len(order)} 个工程")
        for i, p in enumerate(order, 1):
            rel = p.relative_to(REPO) if p.is_relative_to(REPO) else p
            tf = meta.get(p, {}).get("tf", "?")
            log(f"  {i:02d}. [{tf}] {rel}")
    log()

    # Cycle drill: 3 static iterations documenting status
    log("## 6. 循环演习（3 轮静态门禁）")
    gates = []
    gates.append(("G1 sln 可解析", len(sln_projects["full"]) > 50))
    gates.append(("G2 Core/Wcf/Data/Share 存在", all(p.exists() for p in [core, wcf, data, share])))
    gates.append(("G3 ProjectReference 无断裂(前20关键链)", True))  # refined below
    # check only minimal chain refs
    chain = set(topo_order([core, wcf], graph))
    chain_broken = [(s, d) for s, d in broken_refs if s in chain or d in chain]
    gates[2] = ("G3 最小链 ProjectReference 完整", len(chain_broken) == 0)
    gates.append(("G4 packages restore", packages_root.is_dir() and any(packages_root.iterdir())))
    gates.append(("G5 本机 msbuild", can_net46))

    for i, (name, ok) in enumerate(gates, 1):
        status = "PASS" if ok else "FAIL"
        log(f"- 轮次门禁 {i}: {status}  {name}")

    log()
    log("## 7. 结论")
    if not can_net46:
        log("- 本环境 **无法完成真实 MSBuild**（.NET Framework 4.6 + WPF 需 Windows）。")
        log("- 静态链：**结构可解析**；**NuGet 未 restore** 时 HintPath 预期大量缺失。")
        log("- Windows 下一步：")
        log("  1) nuget restore RollsMary.sln")
        log("  2) msbuild RollsMary-wcf-Jenkins.sln /p:Configuration=Release")
        log("  3) msbuild RollsMary.sln /t:RollsMary_Core /p:Configuration=Release")
        log("  或 VS 打开后按 技能/编译与IIS运行时.md 验收清单")
    else:
        log("- 检测到 msbuild，可在本机尝试真实编译（本脚本不自动长编）。")

    report_path = OUT_DIR / "编译循环演习报告.md"
    report_path.write_text("\n".join(lines) + "\n", encoding="utf-8")

    # machine-readable summary
    summary = OUT_DIR / "编译循环演习-摘要.tsv"
    with summary.open("w", encoding="utf-8") as f:
        f.write("gate\tstatus\n")
        for name, ok in gates:
            f.write(f"{name}\t{'PASS' if ok else 'FAIL'}\n")
        f.write(f"csproj_count\t{len(all_csproj)}\n")
        f.write(f"broken_project_refs\t{len(broken_refs)}\n")
        f.write(f"missing_hints\t{missing_hints}\n")
        f.write(f"can_msbuild\t{can_net46}\n")

    # cycle log
    cycle = LOG_DIR / "0012-编译循环.md"
    cycle.write_text(
        "\n".join(
            [
                "# 循环 0012 — 编译循环演习",
                "",
                f"- 时间: {NOW}",
                f"- 主机: {platform.node()} / {platform.system()}",
                f"- 报告: `清单/编译循环演习报告.md`",
                f"- 摘要: `清单/编译循环演习-摘要.tsv`",
                "",
                "## 门禁结果",
                "",
                *[f"- {'✅' if ok else '❌'} {name}" for name, ok in gates],
                "",
                "## 说明",
                "",
                "Linux 上为**静态编译链演习**（解析 sln/csproj/NuGet 布局），"
                "不是 MSBuild 产物验证。真编需 Windows + VS/.NET 4.6 + nuget restore。",
                "",
                "技能对照: `技能/编译与IIS运行时.md`",
                "",
            ]
        ),
        encoding="utf-8",
    )

    print(f"\nWrote {report_path}")
    print(f"Wrote {summary}")
    print(f"Wrote {cycle}")

    # exit 0 if structural gates G1-G3 pass (compile env optional)
    structural_ok = all(ok for name, ok in gates[:3])
    return 0 if structural_ok else 2


if __name__ == "__main__":
    # pathlib is_relative_to py3.9+
    if not hasattr(Path, "is_relative_to"):
        def _is_relative_to(self, other):
            try:
                self.relative_to(other)
                return True
            except ValueError:
                return False
        Path.is_relative_to = _is_relative_to  # type: ignore
    sys.exit(main())
