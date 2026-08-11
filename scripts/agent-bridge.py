#!/usr/bin/env python3
"""
双智能体自动交互桥：编排器(Planner) ↔ 执行器(Reasonix Worker)

- 编排器：读仓库状态 / 门检 / 上轮结果 → 产出下一任务 JSON
- 执行器：reasonix run 执行任务并落盘
- 评审：门检脚本 + 编排器是否宣布 done

用法：
  python3 scripts/agent-bridge.py --goal "维护项目全景严格100%并修复缺口" --max-turns 12
  python3 scripts/agent-bridge.py --goal-file docs/项目全景/BRIDGE-GOAL.md
  python3 scripts/agent-bridge.py --status   # 只看状态
  python3 scripts/agent-bridge.py --once     # 只跑一轮

环境：
  REASONIX_BRIDGE_MODEL   默认 deepseek-pro
  REASONIX_BRIDGE_STEPS   默认 60
"""
from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path("/root/rollsmary-wpf")
DOCS = ROOT / "docs" / "项目全景"
LOG_DIR = DOCS / "bridge-logs"
STATE_PATH = DOCS / "BRIDGE-STATE.json"
DIALOG_PATH = LOG_DIR / "dialogue.jsonl"
GOAL_PATH = DOCS / "BRIDGE-GOAL.md"
GATES = ROOT / "scripts" / "check-loop-gates.py"

MODEL = os.environ.get("REASONIX_BRIDGE_MODEL", "deepseek-pro")
MAX_STEPS = int(os.environ.get("REASONIX_BRIDGE_STEPS", "60"))


def ts() -> str:
    return datetime.now().astimezone().isoformat(timespec="seconds")


def load_env() -> None:
    envf = Path.home() / ".reasonix" / ".env"
    if not envf.exists():
        return
    for line in envf.read_text(encoding="utf-8", errors="replace").splitlines():
        if not line or line.strip().startswith("#") or "=" not in line:
            continue
        k, v = line.split("=", 1)
        os.environ.setdefault(k.strip(), v)


def run(cmd: list[str], timeout: int | None = None) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd,
        cwd=str(ROOT),
        text=True,
        capture_output=True,
        timeout=timeout,
        env=os.environ.copy(),
    )


def reasonix_run(prompt: str, label: str, steps: int | None = None) -> tuple[int, str, Path]:
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    out = LOG_DIR / f"{datetime.now().strftime('%Y%m%d-%H%M%S')}-{label}.log"
    prompt_file = LOG_DIR / f"{datetime.now().strftime('%Y%m%d-%H%M%S')}-{label}.prompt.md"
    prompt_file.write_text(prompt, encoding="utf-8")
    cmd = [
        "reasonix",
        "run",
        "--model",
        MODEL,
        "--max-steps",
        str(steps or MAX_STEPS),
        "--permission-mode",
        "bypassPermissions",
        "--dir",
        str(ROOT),
        "--output-format",
        "text",
        prompt,
    ]
    # long timeout: steps * ~2 min upper bound
    tmo = max(600, (steps or MAX_STEPS) * 90)
    p = run(cmd, timeout=tmo)
    text = (p.stdout or "") + ("\n" + p.stderr if p.stderr else "")
    out.write_text(text, encoding="utf-8")
    return p.returncode, text, out


def append_dialog(role: str, content: str, meta: dict | None = None) -> None:
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    rec = {"at": ts(), "role": role, "content": content[:20000], "meta": meta or {}}
    with DIALOG_PATH.open("a", encoding="utf-8") as f:
        f.write(json.dumps(rec, ensure_ascii=False) + "\n")


def read_gates() -> dict:
    if not GATES.exists():
        return {"pass": False, "issues": ["no gate script"], "honest_score": 0}
    p = run([sys.executable, str(GATES)])
    try:
        return json.loads(p.stdout or "{}")
    except json.JSONDecodeError:
        return {"pass": False, "issues": ["gate json parse fail"], "raw": (p.stdout or "")[:500]}


def load_state() -> dict:
    if STATE_PATH.exists():
        return json.loads(STATE_PATH.read_text(encoding="utf-8"))
    return {
        "status": "idle",
        "turn": 0,
        "goal": None,
        "history": [],
        "last_task": None,
        "last_result_summary": None,
    }


def save_state(st: dict) -> None:
    st["updated_at"] = ts()
    STATE_PATH.write_text(json.dumps(st, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def extract_json_block(text: str) -> dict | None:
    """Extract first fenced ```json ... ``` or bare {...} with required keys."""
    m = re.search(r"```json\s*(\{.*?\})\s*```", text, re.S)
    if m:
        try:
            return json.loads(m.group(1))
        except json.JSONDecodeError:
            pass
    # last resort: find outermost braces containing "action"
    idxs = [m.start() for m in re.finditer(r"\{", text)]
    for i in reversed(idxs[-20:]):
        chunk = text[i:]
        for j in range(len(chunk), 0, -1):
            if chunk[j - 1] != "}":
                continue
            try:
                obj = json.loads(chunk[:j])
                if isinstance(obj, dict) and "action" in obj:
                    return obj
            except json.JSONDecodeError:
                continue
    return None


def planner_prompt(goal: str, st: dict, gates: dict) -> str:
    progress = ""
    pp = DOCS / "PROGRESS.md"
    if pp.exists():
        progress = pp.read_text(encoding="utf-8", errors="replace")[:6000]
    last = st.get("last_result_summary") or "(无)"
    last_task = st.get("last_task") or "(无)"
    return f"""# 角色：编排器（Orchestrator）

你与「执行器 Reasonix Worker」自动协作。你不直接改大量业务代码；你负责决策下一动作。

## 总目标
{goal}

## 门检 JSON
```json
{json.dumps(gates, ensure_ascii=False, indent=2)[:4000]}
```

## 上轮任务
{last_task}

## 上轮结果摘要
{last[:4000]}

## PROGRESS 摘录
{progress}

## 你的输出（硬格式）
只输出一个 JSON 代码块（可先极短中文思考，但最终必须有 json 块）：

```json
{{
  "action": "work" | "done" | "blocked",
  "reason": "一句话理由",
  "title": "短标题",
  "worker_task": "给执行器的完整任务说明（中文，可多段；要求落盘路径、验收标准）",
  "success_criteria": ["可检查条件1", "条件2"],
  "priority": "high|medium|low"
}}
```

规则：
1. 若门检 pass=true 且目标已满足 → action=done
2. 若缺权限/密钥/外部依赖 → action=blocked 并写清缺什么
3. 否则 action=work，worker_task 必须具体、可执行、优先写 docs/项目全景/**
4. 禁止虚高完成度；遵守 LOOP-CRITERIA / check-loop-gates.py
5. 单轮任务要可在约 60 步内完成
"""


def worker_prompt(task: str, title: str, criteria: list) -> str:
    crit = "\n".join(f"- {c}" for c in (criteria or ["完成任务并落盘"]))
    return f"""# 角色：执行器（Reasonix Worker）

你与编排器自动协作。本轮只做编排器下达的任务，完成后简短汇报。

## 任务标题
{title}

## 任务正文
{task}

## 成功标准
{crit}

## 硬规则
- 工作目录：/root/rollsmary-wpf
- 简体中文；路径/标识符原文
- 优先改 docs/项目全景/**；业务源码非必要不改
- 已授权：直接 write_file/edit_file，不要 ask
- 证据优先：结论附 `路径`
- 结束时用 5–10 行中文写「本轮落盘文件列表 + 是否达成功标准」

开始执行。
"""


def summarize_worker(log: str) -> str:
    # keep tail — usually final summary
    lines = log.strip().splitlines()
    tail = "\n".join(lines[-80:])
    return tail[-4000:]


def one_turn(goal: str, st: dict) -> dict:
    gates = read_gates()
    st["last_gates"] = gates

    # Planner
    prc, plog, plog_path = reasonix_run(
        planner_prompt(goal, st, gates), label="planner", steps=min(25, MAX_STEPS)
    )
    append_dialog("planner", plog, {"rc": prc, "log": str(plog_path)})
    plan = extract_json_block(plog)
    if not plan:
        plan = {
            "action": "work",
            "reason": "编排器未产出合法 JSON，回退默认维护任务",
            "title": "门检与进度对齐",
            "worker_task": (
                "读取 scripts/check-loop-gates.py 输出与 docs/项目全景/PROGRESS.md；"
                "若 pass=false 则按 issues 逐项补齐 modules/阶段表；"
                "若 pass=true 则更新 BRIDGE 状态说明与 README 读序。"
            ),
            "success_criteria": ["门检 issues 减少或 pass=true", "PROGRESS 与诚实分一致"],
            "priority": "high",
        }
        append_dialog("system", "planner JSON fallback used", {})

    action = (plan.get("action") or "work").lower()
    st["last_plan"] = plan
    append_dialog("planner_plan", json.dumps(plan, ensure_ascii=False), {})

    if action == "done":
        st["status"] = "completed"
        st["stop_reason"] = plan.get("reason") or "planner_done"
        save_state(st)
        return {"action": "done", "plan": plan, "gates": gates}

    if action == "blocked":
        st["status"] = "blocked"
        st["stop_reason"] = plan.get("reason") or "blocked"
        save_state(st)
        return {"action": "blocked", "plan": plan, "gates": gates}

    # Worker
    title = plan.get("title") or "untitled"
    task = plan.get("worker_task") or plan.get("reason") or "无任务"
    criteria = plan.get("success_criteria") or []
    st["last_task"] = f"{title}\n{task}"
    wrc, wlog, wpath = reasonix_run(worker_prompt(task, title, criteria), label="worker")
    summary = summarize_worker(wlog)
    st["last_result_summary"] = summary
    append_dialog("worker", summary, {"rc": wrc, "log": str(wpath), "title": title})

    gates2 = read_gates()
    st["last_gates"] = gates2
    st["history"] = (st.get("history") or [])[-40:] + [
        {
            "at": ts(),
            "title": title,
            "action": action,
            "worker_rc": wrc,
            "honest_score": gates2.get("honest_score"),
            "pass": gates2.get("pass"),
        }
    ]
    save_state(st)
    return {"action": "work", "plan": plan, "worker_rc": wrc, "gates": gates2, "summary": summary}


def print_status() -> None:
    st = load_state()
    gates = read_gates()
    print(json.dumps({"state": st, "gates": gates, "dialog": str(DIALOG_PATH)}, ensure_ascii=False, indent=2))


def main() -> int:
    load_env()
    os.environ["PATH"] = (
        str(Path.home() / ".local/bin")
        + ":"
        + str(Path.home() / ".cache/picident")
        + ":"
        + os.environ.get("PATH", "")
    )

    ap = argparse.ArgumentParser(description="Grok/编排器 ↔ Reasonix 自动交互桥")
    ap.add_argument("--goal", default="", help="协作总目标")
    ap.add_argument("--goal-file", default="", help="从文件读目标")
    ap.add_argument("--max-turns", type=int, default=12)
    ap.add_argument("--once", action="store_true", help="只交互一轮")
    ap.add_argument("--status", action="store_true")
    ap.add_argument("--interval", type=int, default=3, help="轮间秒数")
    args = ap.parse_args()

    if args.status:
        print_status()
        return 0

    goal = args.goal.strip()
    if args.goal_file:
        gf = Path(args.goal_file)
        if not gf.is_absolute():
            gf = ROOT / gf
        goal = gf.read_text(encoding="utf-8", errors="replace").strip()
    if not goal and GOAL_PATH.exists():
        goal = GOAL_PATH.read_text(encoding="utf-8", errors="replace").strip()
    if not goal:
        goal = (
            "保持 docs/项目全景 严格 100%（check-loop-gates.py pass），"
            "发现缺口则自动派发执行器修复；无缺口则整理文档索引并 done。"
        )

    GOAL_PATH.parent.mkdir(parents=True, exist_ok=True)
    GOAL_PATH.write_text(goal + "\n", encoding="utf-8")

    st = load_state()
    st["status"] = "running"
    st["goal"] = goal
    st["stop_reason"] = None
    save_state(st)
    append_dialog("system", f"bridge start goal={goal[:500]}", {"model": MODEL})

    max_turns = 1 if args.once else args.max_turns
    for i in range(1, max_turns + 1):
        st = load_state()
        st["turn"] = i
        save_state(st)
        print(f"[{ts()}] turn {i}/{max_turns} planner→worker", flush=True)
        try:
            result = one_turn(goal, st)
        except subprocess.TimeoutExpired:
            append_dialog("system", "timeout on reasonix", {"turn": i})
            st = load_state()
            st["status"] = "error"
            st["stop_reason"] = "timeout"
            save_state(st)
            return 2
        except Exception as e:
            append_dialog("system", f"error: {e}", {"turn": i})
            st = load_state()
            st["status"] = "error"
            st["stop_reason"] = str(e)
            save_state(st)
            return 2

        print(
            f"[{ts()}] action={result.get('action')} "
            f"gates_pass={result.get('gates', {}).get('pass')} "
            f"score={result.get('gates', {}).get('honest_score')}",
            flush=True,
        )
        if result.get("action") in ("done", "blocked"):
            print(f"[{ts()}] stop: {result.get('action')}", flush=True)
            return 0 if result.get("action") == "done" else 3
        if not args.once:
            time.sleep(max(0, args.interval))

    st = load_state()
    if st.get("status") == "running":
        st["status"] = "stopped_max_turns"
        st["stop_reason"] = f"max_turns_{max_turns}"
        save_state(st)
    print(f"[{ts()}] finished status={st.get('status')}", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
