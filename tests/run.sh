#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/layout.sh
. "$ROOT/lib/layout.sh"

CONFIG="$ROOT/config/layouts.yml"

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

[[ -f "$CONFIG" ]] || fail "config missing"

python3 - "$CONFIG" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

assert data["version"] == 1
assert set(data["layouts"]) == {"backups", "review", "ops"}
PY

[[ "$(list_layouts "$CONFIG" | wc -l)" -eq 3 ]] || fail "layout count"

first="$(windows_for "$CONFIG" backups | head -n 1 | cut -f1)"
[[ "$first" == "shell" ]] || fail "first window"

TMUX_LAYOUT_CONFIG="$CONFIG" "$ROOT/bin/tmux-up" -L | grep -q '^backups$' || fail "env config"

out="$("$ROOT/bin/tmux-up" -d -l backups)"
grep -q 'new-session -d -s work' <<<"$out" || fail "dry run session"
grep -q 'send-keys' <<<"$out" || fail "dry run command"

if "$ROOT/bin/tmux-up" -l missing >/dev/null 2>&1; then
  fail "missing layout accepted"
fi

printf 'ok\n'
