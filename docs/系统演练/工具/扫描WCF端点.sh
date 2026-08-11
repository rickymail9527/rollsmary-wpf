#!/usr/bin/env bash
# 只读：抽出 Core/App.config 与 Wcf 相关 endpoint
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
OUT="$(cd "$(dirname "$0")/.." && pwd)/清单/WCF端点.txt"
{
  echo "# WCF / 客户端端点扫描"
  echo "# $(date -Iseconds)"
  echo
  echo "## AppSettings EndPoint*"
  rg -n "EndPointAddress|endpoint address=" "$ROOT/RollsMary/RollsMary.Core/App.config" 2>/dev/null || true
  echo
  echo "## CoreService endpoints"
  rg -n "CoreService\.svc" "$ROOT/RollsMary/RollsMary.Core" -g "*.config" 2>/dev/null || true
  echo
  echo "## Wcf service names (Web.config)"
  rg -n 'service name=' "$ROOT/RollsMary/RollsMary.Wcf/Web.config" 2>/dev/null || true
  echo
  echo "## Wcf connection configSource"
  rg -n "configSource|connectionString" "$ROOT/RollsMary/RollsMary.Wcf/Web.config" 2>/dev/null | head -40 || true
  echo
  echo "## DBConfig files in Wcf folder"
  ls -1 "$ROOT/RollsMary/RollsMary.Wcf"/DBConfig*.config "$ROOT/RollsMary/RollsMary.Wcf"/DbConfig*.config 2>/dev/null || true
} | tee "$OUT"
