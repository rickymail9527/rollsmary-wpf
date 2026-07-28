#!/usr/bin/env python3
"""Shared drill SQL/docker env for 系统演练 tools (not production).

Env (optional; defaults match local Docker 演练):
  ROLLSMARY_ROOT       repo root (else GITHUB_WORKSPACE, else auto from this file)
  ROLLSMARY_SQL_CONTAINER  docker container name (default rollsmary-sql)
  ROLLSMARY_SQL_USER       default sa
  ROLLSMARY_SQL_PASSWORD   default drill password (override in CI secrets)
  ROLLSMARY_SQL_DB         default RollsMary
  ROLLSMARY_SQLCMD_BIN     path inside container (default /opt/mssql-tools18/bin/sqlcmd)
"""
from __future__ import annotations

import os
from pathlib import Path


def repo_root() -> Path:
    for key in ("ROLLSMARY_ROOT", "GITHUB_WORKSPACE"):
        v = os.environ.get(key)
        if v:
            return Path(v).resolve()
    # tools/ -> 系统演练 -> docs -> repo
    return Path(__file__).resolve().parents[3]


def sqlcmd_base(
    *, database: str | None = None, with_db: bool = True
) -> list[str]:
    """Build docker exec sqlcmd argv.

    with_db=False: omit -d (caller adds per-catalog), used by docker部署结构.
    """
    # empty string from Actions secrets/vars must not override defaults
    container = os.environ.get("ROLLSMARY_SQL_CONTAINER") or "rollsmary-sql"
    user = os.environ.get("ROLLSMARY_SQL_USER") or "sa"
    password = os.environ.get("ROLLSMARY_SQL_PASSWORD") or "RollsMary_Str0ng!"
    sqlcmd_bin = (
        os.environ.get("ROLLSMARY_SQLCMD_BIN") or "/opt/mssql-tools18/bin/sqlcmd"
    )
    cmd = [
        "docker",
        "exec",
        "-i",
        container,
        sqlcmd_bin,
        "-S",
        "localhost",
        "-U",
        user,
        "-P",
        password,
        "-C",
    ]
    if with_db:
        db = (
            database
            if database is not None
            else os.environ.get("ROLLSMARY_SQL_DB", "RollsMary")
        )
        if db:
            cmd.extend(["-d", db])
    return cmd
