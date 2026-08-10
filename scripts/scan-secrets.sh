#!/usr/bin/env bash
# P0 credential / secret pattern scan for rollsmary-wpf source tree.
# Exit 0 if no high-risk hits; exit 1 if known-bad literals remain in *.cs (active source).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "=== P0 secret scan: $ROOT ==="
echo

FAIL=0

# Known-bad literals that must not reappear in C# source after security P0
PATTERNS=(
  'P@ssw0rdSCG'
  'ldapreadersvc3'
  'ACS_IM_SERVICE_UJWS6F9KQZ'
  'LoginKey = "123456"'
  'SerializeObject\(rt\).*UserLogin|UserLogin.*SerializeObject\(rt\)'
)

echo "-- C# high-risk literals --"
for pat in "${PATTERNS[@]}"; do
  if rg -n --glob '*.cs' -e "$pat" RollsMary 2>/dev/null | head -20; then
    echo "FAIL: pattern matched: $pat"
    FAIL=1
  else
    echo "OK: no match for: $pat"
  fi
done

echo
echo "-- UserLogin must use safe log helper --"
if rg -n 'FormatSafeUserLoginLogParam' RollsMary/RollsMary.Wcf/Services/CoreService.svc.cs >/dev/null; then
  echo "OK: FormatSafeUserLoginLogParam present"
else
  echo "FAIL: FormatSafeUserLoginLogParam missing"
  FAIL=1
fi

echo
echo "-- Informational: connectionString Password= in tracked configs (review; many are legacy) --"
# only list if not gitignored hard — still useful
rg -n --glob '*.{config,xml}' -e 'Password=[^"]+' RollsMary 2>/dev/null | head -40 || true
echo "(truncated; deploy secrets should live outside git)"

echo
if [[ "$FAIL" -eq 0 ]]; then
  echo "RESULT: PASS (P0 C# literals clean)"
  exit 0
else
  echo "RESULT: FAIL"
  exit 1
fi
