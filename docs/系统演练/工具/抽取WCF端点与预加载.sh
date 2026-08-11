#!/usr/bin/env bash
# 只读：抽取 Core App.config endpoint + LoginViewModel 预加载方法名
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
OUT="$ROOT/docs/系统演练/清单/启动预加载与端点摘录.txt"
CORE_CFG="$ROOT/RollsMary/RollsMary.Core/App.config"
LOGIN_VM="$ROOT/RollsMary/RollsMary.Core/ViewModel/LoginViewModel.cs"
WCF_WEB="$ROOT/RollsMary/RollsMary.Wcf/Web.config"

{
  echo "# auto $(date -Iseconds)"
  echo
  echo "===== AppSettings endpoints ====="
  rg -n 'EndPointAddress|UPDATE_ENDPOINT|IsAllowTryDomainLogin|AutoUpdateOn' "$CORE_CFG" || true
  echo
  echo "===== client endpoint address (first 40) ====="
  rg -n 'endpoint address=' "$CORE_CFG" | head -40 || true
  echo
  echo "===== Wcf configSource ====="
  rg -n 'configSource|connectionStrings' "$WCF_WEB" | head -20 || true
  echo
  echo "===== LoginViewModel preload-ish calls ====="
  rg -n 'GetCompany_UserControl|GetSysTable|GetLookup|GetLoginInfo|GetAddressList|GetCreditDay|GetSMS|GetDepartment|GetCRMDB|LoadRegister|ProcessStartUp|GetChipList|GetRoleFunction' \
    "$LOGIN_VM" || true
  echo
  echo "===== Wcf Services *.svc ====="
  ls "$ROOT/RollsMary/RollsMary.Wcf/Services/"*.svc 2>/dev/null | xargs -I{} basename {}
} > "$OUT"

echo "wrote $OUT"
