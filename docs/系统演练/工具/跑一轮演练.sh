#!/usr/bin/env bash
# 一键：跑本目录下只读工具，刷新清单/模拟（不碰业务源码）
set -euo pipefail
BASE="$(cd "$(dirname "$0")/.." && pwd)"
TOOLS="$BASE/工具"
LEDGER_TOOL="$(cd "$BASE/../注释账本/工具" 2>/dev/null && pwd || true)"

echo "======== 系统演练：跑一轮 ========"
bash "$TOOLS/统计库源控规模.sh"
bash "$TOOLS/扫描连接配置.sh" || true
bash "$TOOLS/生成WPF模块清单.sh"
python3 "$TOOLS/抽取登录依赖.py"
bash "$TOOLS/抽取ProcessLogin门禁.sh" || true
bash "$TOOLS/抽取多库连接名.sh" || true
bash "$TOOLS/抽取mSysTableItemCode.sh" || true
bash "$TOOLS/抽取注释exec清单.sh" || true
bash "$TOOLS/抽取登录表依赖.sh" || true
bash "$TOOLS/抽取WCF端点与预加载.sh" || true

# 对仓库结构源控做一次「像恢复包」抽样分析（仅 Tables 头文件太慢则只抽登录相关）
if [[ -n "${LEDGER_TOOL:-}" && -x "$LEDGER_TOOL/分析恢复SQL.sh" ]]; then
  echo "---- 登录相关 SQL 文件类型抽样 ----"
  mkdir -p "$BASE/清单"
  "$LEDGER_TOOL/分析恢复SQL.sh" \
    "$(cd "$BASE/../.." && pwd)/DB-Source Control/RollsmaryDB/Stored Procedures/spa.ProcessLogin.sql" \
    | tee "$BASE/清单/抽样-ProcessLogin-脚本分析.txt" >/dev/null || true
fi

echo "======== 编译循环（静态） ========"
python3 "$TOOLS/编译循环演习.py" || true

echo "======== 收口校验 ========"
bash "$TOOLS/验证离线收口.sh" || true

echo "======== 完成 ========"
echo "清单: $BASE/清单"
echo "模拟: $BASE/模拟"
ls -la "$BASE/清单" "$BASE/模拟" 2>/dev/null | head -40
