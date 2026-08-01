#!/usr/bin/env bash
# shellcheck shell=bash

layout_config() {
  local root="$1"
  printf '%s\n' "${TMUX_LAYOUT_CONFIG:-$root/config/layouts.yml}"
}

list_layouts() {
  local file="$1"
  python3 - "$file" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

for name in sorted(data["layouts"]):
    print(name)
PY
}

default_layout() {
  local file="$1"
  python3 - "$file" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

print(data.get("defaults", {}).get("layout", ""))
PY
}

layout_exists() {
  local file="$1"
  local layout="$2"
  python3 - "$file" "$layout" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

raise SystemExit(0 if sys.argv[2] in data["layouts"] else 1)
PY
}

windows_for() {
  local file="$1"
  local layout="$2"
  python3 - "$file" "$layout" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as handle:
    data = json.load(handle)

for window in data["layouts"][sys.argv[2]]["windows"]:
    print(f"{window['name']}\t{window.get('command', '')}")
PY
}
