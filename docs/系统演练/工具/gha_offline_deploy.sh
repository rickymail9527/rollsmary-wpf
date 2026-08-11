#!/usr/bin/env bash
# GitHub Actions / local entry for stage-1 offline drill deploy (D1).
# Modes:
#   verify     — docs package integrity only (no SQL)
#   e2e        — probes only (skip seed re-apply)
#   seed-e2e   — re-apply demo seeds + e2e (default for deploy job)
#   full       — structure deploy (slow) + seed-e2e
#   fail-sql   — intentional fail (wrong container) for A4 red-path proof
#
# Env: ROLLSMARY_ROOT / GITHUB_WORKSPACE, ROLLSMARY_SQL_*, see sqlcmd_env.py
set -euo pipefail

MODE="${1:-seed-e2e}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${ROLLSMARY_ROOT:-${GITHUB_WORKSPACE:-$SCRIPT_DIR/../../..}}" && pwd)"
export ROLLSMARY_ROOT="$ROOT"
export PYTHONPATH="${SCRIPT_DIR}${PYTHONPATH:+:$PYTHONPATH}"

OUT_DIR="${ROLLSMARY_OUT_DIR:-$ROOT/docs/系统演练/清单/gha-artifacts}"
mkdir -p "$OUT_DIR"
TS="$(date -u +%Y%m%dT%H%M%SZ)"
RUN_DIR="$OUT_DIR/run-$TS"
mkdir -p "$RUN_DIR"

echo "=== gha_offline_deploy mode=$MODE root=$ROOT out=$RUN_DIR ==="

cd "$ROOT"

verify_docs() {
  bash "$SCRIPT_DIR/验证离线收口.sh"
}

require_docker_sql() {
  local c="${ROLLSMARY_SQL_CONTAINER:-rollsmary-sql}"
  if ! docker inspect -f '{{.State.Running}}' "$c" 2>/dev/null | grep -q true; then
    echo "FAIL: container $c not running" >&2
    exit 1
  fi
}

run_e2e() {
  local skip="${1:-}"
  local rc=0
  # do not toggle set -e globally (breaks fail-sql handler)
  if [[ "$skip" == "skip-seeds" ]]; then
    python3 "$SCRIPT_DIR/演示e2e验收.py" --out-dir "$RUN_DIR" --skip-seeds || rc=$?
  else
    python3 "$SCRIPT_DIR/演示e2e验收.py" --out-dir "$RUN_DIR" || rc=$?
  fi
  if [[ $rc -ne 0 ]]; then
    echo "FAIL: e2e exit=$rc" >&2
    return "$rc"
  fi
  if grep -qE 'probes_ok=11/11' "$RUN_DIR"/demo-e2e-summary.txt 2>/dev/null; then
    echo "E2E summary OK"
    return 0
  fi
  echo "FAIL: e2e summary not 11/11" >&2
  return 1
}

run_struct() {
  require_docker_sql
  python3 "$SCRIPT_DIR/docker部署结构.py" \
    --only all \
    --sp-rounds "${ROLLSMARY_SP_ROUNDS:-8}" \
    --log "$RUN_DIR/struct-deploy.log"
}

case "$MODE" in
  verify)
    verify_docs
    echo "MODE_VERIFY_OK" | tee "$RUN_DIR/status.txt"
    ;;
  e2e)
    require_docker_sql
    run_e2e skip-seeds
    echo "MODE_E2E_OK" | tee "$RUN_DIR/status.txt"
    ;;
  seed-e2e)
    require_docker_sql
    run_e2e
    echo "MODE_SEED_E2E_OK" | tee "$RUN_DIR/status.txt"
    ;;
  full)
    require_docker_sql
    run_struct
    run_e2e
    echo "MODE_FULL_OK" | tee "$RUN_DIR/status.txt"
    ;;
  fail-sql)
    export ROLLSMARY_SQL_CONTAINER="${ROLLSMARY_FAIL_CONTAINER:-rollsmary-sql-DOES-NOT-EXIST}"
    set +e
    run_e2e skip-seeds
    rc=$?
    set -e
    if [[ $rc -eq 0 ]]; then
      echo "FAIL: fail-sql mode unexpectedly succeeded" >&2
      exit 1
    fi
    echo "MODE_FAIL_SQL_EXPECTED_RED rc=$rc" | tee "$RUN_DIR/status.txt"
    # Non-zero so GHA step fails (A4); fail-proof job uses continue-on-error
    exit 1
    ;;
  *)
    echo "usage: $0 {verify|e2e|seed-e2e|full|fail-sql}" >&2
    exit 2
    ;;
esac

echo "artifact_dir=$RUN_DIR"
ls -la "$RUN_DIR" || true
