#!/usr/bin/env bash
# Auto-loop: deepen docs/项目全景 until score==100 and quality gates pass.
# Stop only when LOOP-CRITERIA.md is satisfied (or max_rounds).
set -uo pipefail

ROOT="/root/rollsmary-wpf"
DOCS="$ROOT/docs/项目全景"
LOGDIR="$DOCS/loop-logs"
STATE="$DOCS/LOOP-STATE.json"
CRITERIA="$DOCS/LOOP-CRITERIA.md"
MAX_ROUNDS="${MAX_ROUNDS:-25}"
MODEL="${REASONIX_LOOP_MODEL:-deepseek-pro}"
MAX_STEPS="${REASONIX_LOOP_STEPS:-80}"

export PATH="${HOME}/.local/bin:${HOME}/.cache/picident:${PATH}"
if [[ -f "${HOME}/.reasonix/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "${HOME}/.reasonix/.env"
  set +a
fi

mkdir -p "$LOGDIR" "$DOCS/modules"
cd "$ROOT"

ts() { date -Iseconds; }

parse_score() {
  # Honest score = min(P1..P6). Checker exits 1 when gates fail — ignore that exit code.
  local s
  s=$(python3 "$ROOT/scripts/check-loop-gates.py" 2>/dev/null | python3 -c "import sys,json; d=json.load(sys.stdin); print(int(d.get('honest_score') or 0))" 2>/dev/null) || true
  if [[ -z "$s" ]] || ! [[ "$s" =~ ^[0-9]+$ ]]; then
    s=0
  fi
  echo "$s"
}

check_gates() {
  python3 "$ROOT/scripts/check-loop-gates.py"
}

update_state() {
  local round="$1" score="$2" pack="$3" status="$4" reason="${5:-}"
  python3 - <<PY
import json
from pathlib import Path
from datetime import datetime, timezone
p = Path("$STATE")
data = json.loads(p.read_text()) if p.exists() else {}
data["round"] = int("$round")
data["score"] = int("$score")
data["current_pack"] = "$pack" or None
data["status"] = "$status"
data["updated_at"] = datetime.now().astimezone().isoformat(timespec="seconds")
if "$reason":
    data["stop_reason"] = "$reason"
hist = data.setdefault("history", [])
hist.append({"round": int("$round"), "score": int("$score"), "pack": "$pack", "at": data["updated_at"]})
# keep last 50
data["history"] = hist[-50:]
if "$pack" and "$pack" not in data.get("completed_packs", []) and "$status" in ("running", "completed"):
    # only mark completed packs when score improved after pack - handled by caller via completed list
    pass
p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
print("state updated", data["round"], data["score"], data["status"])
PY
}

mark_pack_done() {
  local pack="$1"
  python3 - <<PY
import json
from pathlib import Path
p = Path("$STATE")
data = json.loads(p.read_text())
packs = data.setdefault("completed_packs", [])
if "$pack" not in packs:
    packs.append("$pack")
p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
PY
}

# Ordered work packs until STRICT 100% (see LOOP-CRITERIA.md) — 2026-08-09 扩展 I/J/K 冲刺绝对100%
PACKS=(
  "A:登录链C#深潜:modules/CoreInfo-ProcessLogin.md"
  "B:WCF契约全量:modules/WCF-契约地图.md"
  "C:数据库项目深潜:modules/DB-项目对比.md"
  "D:SignalR+IM:modules/SignalR-IM-深潜.md"
  "E1:Rolling深潜:modules/Rolling.md"
  "E2:Master深潜:modules/Master.md"
  "E3:Settlement深潜:modules/Settlement.md"
  "E4:Accounting深潜:modules/Accounting.md"
  "E5:Marker深潜:modules/Marker.md"
  "E6:Poker深潜:modules/Poker.md"
  "F:跨切面与配置术语:08-跨切面能力.md"
  "G:断言与盲区收口:10-盲区与续写清单.md"
  "H:严格对齐100分:PROGRESS.md"
  "I:ACCESS_CODE与离线登录:modules/AccessCode-Offline.md"
  "J:长尾模块与Trigger:modules/TailModules-Trigger.md"
  "K:L4真机与全量世界:docs/系统演练/模拟/L4-全量世界-VERIFY.md"
)


pick_pack() {
  # return first pack whose artifact missing or score<100 needing H
  local score
  score=$(parse_score)
  local item id title artifact fpath
  for item in "${PACKS[@]}"; do
    id="${item%%:*}"
    rest="${item#*:}"
    title="${rest%%:*}"
    artifact="${rest#*:}"
    if [[ "$artifact" == docs/* ]]; then
      fpath="$ROOT/$artifact"
    else
      fpath="$DOCS/$artifact"
    fi
    if [[ ! -f "$fpath" ]] || [[ $(wc -c < "$fpath") -lt 200 ]]; then
      echo "$id|$title|$artifact"
      return 0
    fi
  done
  # all artifacts exist but score < 100 → force H
  if [[ "$score" -lt 100 ]]; then
    echo "H|补齐至100分|PROGRESS.md"
    return 0
  fi
  # gates still fail
  if ! check_gates >/dev/null 2>&1; then
    echo "H|质量门补齐|PROGRESS.md"
    return 0
  fi
  echo "DONE||"
}

build_prompt() {
  local id="$1" title="$2" artifact="$3" score="$4" round="$5"
  cat <<EOF
# 自动循环第 ${round} 轮 · 任务包 ${id}：${title}

工作目录：/root/rollsmary-wpf
当前加权完成度：${score}/100
停止条件见：docs/项目全景/LOOP-CRITERIA.md
你必须把本轮结果**落盘**，禁止只口头总结。

## 严格评分约束（硬）
- 必须维护 PROGRESS.md「总体进度」表：P1–P6 每行第三列为真实 %
- **禁止虚高**：若任一 Pi&lt;100，加权工程完成度不得写 100/100
- 诚实分 = min(P1..P6)；加权分必须 ≤ 诚实分；目标两者都到 100
- 未完成必须写清缺口；完成才可把对应 Pi 调到 100
- 必出 modules 含 Marker.md / Poker.md（≥800B、≥40行、≥8处路径证据）
- 停止条件见 LOOP-CRITERIA.md；由 scripts/check-loop-gates.py 机器判定


## 本轮硬目标
1. 完成任务包 **${id}**，主要产出：\`docs/项目全景/${artifact}\`（充实、有路径证据）
2. 同步更新相关主文档（01–10 中受影响的章节）
3. 更新 \`docs/项目全景/PROGRESS.md\`：
   - 刷新各阶段完成度 %
   - 更新 **加权工程完成度：N/100**（有理由；证据够才能上调；目标最终 100）
   - 记录本轮完成的任务包 ${id}
4. 更新 \`docs/项目全景/10-盲区与续写清单.md\`：关闭本轮已解决的高优先级盲区
5. 若本轮后认为已达 100%，在 PROGRESS 写明质量门全部打勾

## 任务包内容（执行这个）

$(case "$id" in
  A) cat <<'T'
追踪 ProcessLogin 的 C# 端完整实现：
1. 读 RollsMary/RollsMary.Data 中 CoreInfo / ProcessLogin
2. 确认 SHA1/Lang.wSalt 调用
3. 读 AcsUtils.SHA1（或等价）实现
4. 域处理 GetSuncityCasinoEmployeeID 等
5. 输出 docs/项目全景/modules/CoreInfo-ProcessLogin.md
6. 回写 06-登录与权限链路.md 补证据
T
  ;;
  B) cat <<'T'
扫描 WCF 契约：
1. rg OperationContract 于 RollsMary.Wcf/Interfaces 与 CRM.Wcf
2. 列出接口/方法/实现类
3. 输出 docs/项目全景/modules/WCF-契约地图.md
4. 回写 03-架构分层.md
T
  ;;
  C) cat <<'T'
数据库项目深潜：
1. 枚举 CRM.Db / Rollex.Db / RollexAcct.Db / RollsMary_Operate.Db 等对象规模
2. 对比 DB-Source Control 与根 CrmDB/RollsmaryDB
3. 输出 docs/项目全景/modules/DB-项目对比.md
4. 回写 05-数据与库.md
T
  ;;
  D) cat <<'T'
SignalR + IM：
1. 找所有 Hub 类与公开方法
2. IM.WebAPI WebServices 入口
3. 输出 docs/项目全景/modules/SignalR-IM-深潜.md
4. 回写 03 与 08
T
  ;;
  E1) cat <<'T'
Rolling 深潜：吸收 docs/系统演练 相关 + 源码入口，输出 modules/Rolling.md，更新 04
T
  ;;
  E2) cat <<'T'
Master 深潜：权限维护地图 + 源码，输出 modules/Master.md，更新 04
T
  ;;
  E3) cat <<'T'
Settlement 深潜：出粮/佣金，输出 modules/Settlement.md，更新 04
T
  ;;
  E4) cat <<'T'
Accounting 深潜：月结/会计，输出 modules/Accounting.md，更新 04
T
  ;;
  E5) cat <<'T'
Marker + Poker 深潜：输出 modules/Marker.md 与 modules/Poker.md，更新 04
T
  ;;
  F) cat <<'T'
跨切面加深：NLog、队列 Type、SMS、报表引擎证据，重写充实 08-跨切面能力.md
T
  ;;
  G) cat <<'T'
验证 10 中「未验证断言」表；高优先级盲区关闭；更新 10 与 PROGRESS
T
  ;;
  H) cat <<'T'
严格收口：运行并满足 scripts/check-loop-gates.py 全部条件。
1. 补齐任何缺失 modules（含 Marker/Poker）
2. 把 PROGRESS 阶段表 P1–P6 全部改为真实 100%（证据不足则先补文档再改）
3. 加权工程完成度只能在 P1–P6 全 100 后写 100/100
4. 删除摘要区「待深潜/收口中」矛盾表述
5. 更新 07/08/09 使配置/跨切面/术语达标
6. README 同步完成度
T
  ;;
  I) cat <<'T'
ACCESS_CODE 与离线登录深潜：
1. rg ACCESS_CODE / Offline / mDomain / wGUID 于 RollsMary.Data / RollsMary.Wcf / RollsMary.Core
2. 梳理 ACCESS_CODE 生成/校验 SP 与 WCF 接口（含失败码）
3. 离线登录模式实现（搜索 Offline 相关类与本地缓存）
4. mDomain 与 AD/LDAP 映射（含 wGUID 注释段）
5. 输出 docs/项目全景/modules/AccessCode-Offline.md（≥40行/≥8路径证据）
6. 回写 06-登录与权限链路.md 与 10-盲区清单关闭对应 3 项
T
  ;;
  J) cat <<'T'
长尾模块与 Trigger 深潜：
1. 分别 rg BPlay / RollsMary.EMI / RollsMary.Expense / pForeign / SupportTools / ToolsBox
2. 枚举 DB-Source Control 下 Trigger 逻辑与只读账户权限
3. 统计 OperateDB/SUNERP/ArchiveDB .sql 规模
4. 梳理 NLog / SMS 网关 / 报表引擎 / 人脸识别 / 打印 / 导出 末梢证据
5. 输出 docs/项目全景/modules/TailModules-Trigger.md（≥40行/≥8路径证据）
6. 回写 04-业务域模块卡（长尾域从 ○→⭐）与 08-跨切面能力.md 与 10-盲区清单
T
  ;;
  K) cat <<'T'
L4 真机与全量世界 VERIFY：
1. 基于 tools/RollsMary.Drill.Cli 与 gha_offline_deploy.sh full 链路，整理 Windows IIS 部署 + DrillAutoLogin 无头登录探针步骤
2. 定义生产 bak 全量世界与 _Doc/_Rpt 影子库验证清单
3. 输出 docs/系统演练/模拟/L4-全量世界-VERIFY.md（含分步命令、预期输出、失败码对照）
4. 回写 07-配置与部署.md §部署拓扑
T
  ;;
  *) echo "执行盲区清单中的下一高优先级项并落盘" ;;
esac)

## 规则
- 简体中文；路径/符号原文
- 只写 docs/项目全景/**（可改 CHANGELOG 一行）
- 禁止改业务 .cs 源码
- 证据优先：结论后跟 \`路径\`
- 已授权写入：直接 write_file/edit_file，不要 ask
- 大量 bash/rg 枚举；关键文件 read_file

开始执行任务包 ${id}。
EOF
}

echo "[$(ts)] loop start max_rounds=$MAX_ROUNDS model=$MODEL" | tee -a "$LOGDIR/loop.log"
update_state 0 "$(parse_score)" "" "running" ""

round=0
while (( round < MAX_ROUNDS )); do
  round=$((round + 1))
  score=$(parse_score)
  gate_json=$(check_gates 2>/dev/null || true)
  echo "[$(ts)] round=$round score=$score gates=$gate_json" | tee -a "$LOGDIR/loop.log"

  # 绝对100%：若还有 I/J/K 等新包未落盘，即使 gates 已过也继续
  pending_pack=$(pick_pack 2>/dev/null || true)
  if [[ "$pending_pack" == DONE* ]] && check_gates >/tmp/gates.json 2>/dev/null; then
    echo "[$(ts)] ALL GATES PASSED and no pending packs score=$(parse_score)" | tee -a "$LOGDIR/loop.log"
    update_state "$round" "$(parse_score)" "" "completed" "all_gates_passed"
    mark_pack_done "ALL"
    echo "COMPLETED 100%" | tee -a "$LOGDIR/loop.log"
    exit 0
  fi

  pick=$(pick_pack)
  if [[ "$pick" == DONE* ]]; then
    # force final H if score not 100
    if [[ "$(parse_score)" -lt 100 ]]; then
      pick="H|补齐至100分|PROGRESS.md"
    else
      echo "[$(ts)] packs done but gates fail; forcing H" | tee -a "$LOGDIR/loop.log"
      pick="H|质量门补齐|PROGRESS.md"
    fi
  fi

  id="${pick%%|*}"
  rest="${pick#*|}"
  title="${rest%%|*}"
  artifact="${rest#*|}"
  echo "[$(ts)] running pack=$id title=$title artifact=$artifact" | tee -a "$LOGDIR/loop.log"
  update_state "$round" "$score" "$id" "running" ""

  prompt_file="$LOGDIR/round-${round}-${id}.prompt.md"
  build_prompt "$id" "$title" "$artifact" "$score" "$round" > "$prompt_file"
  out_file="$LOGDIR/round-${round}-${id}.log"

  # Unattended full write permission
  set +e
  reasonix run \
    --model "$MODEL" \
    --max-steps "$MAX_STEPS" \
    --permission-mode bypassPermissions \
    --dir "$ROOT" \
    --output-format text \
    "$(cat "$prompt_file")" \
    >"$out_file" 2>&1
  rc=$?
  echo "[$(ts)] pack=$id exit=$rc" | tee -a "$LOGDIR/loop.log"

  if [[ -f "$DOCS/$artifact" ]] && [[ $(wc -c < "$DOCS/$artifact") -ge 200 ]]; then
    mark_pack_done "$id"
  fi

  new_score=$(parse_score)
  update_state "$round" "$new_score" "$id" "running" ""
  echo "[$(ts)] after pack=$id score=$new_score" | tee -a "$LOGDIR/loop.log"

  # brief pause to avoid API thrash
  sleep 2
done

final=$(parse_score)
if check_gates >/dev/null 2>&1; then
  update_state "$round" "$final" "" "completed" "all_gates_passed"
  echo "[$(ts)] COMPLETED after rounds score=$final" | tee -a "$LOGDIR/loop.log"
  exit 0
fi

update_state "$round" "$final" "" "stopped_max_rounds" "max_rounds_reached_score_${final}"
echo "[$(ts)] STOPPED max_rounds score=$final (not 100)" | tee -a "$LOGDIR/loop.log"
exit 2
