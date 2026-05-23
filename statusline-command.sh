#!/usr/bin/env bash
# Claude Code statusline — context window progress bar
#
# Displays a color-coded progress bar showing context window usage:
#   [████████░░░░░░░░░░░░] 42%  Claude Sonnet 4.6  my-project
#
# Color thresholds:
#   Green  — below 50%
#   Yellow — 50% to 89%
#   Red    — 90% and above
#
# Requires: Git Bash, Python 3.x (no jq needed)
# Install:  see README.md

# ---------------------------------------------------------------
# CONFIGURATION — update PYTHON path for your machine
# ---------------------------------------------------------------
PYTHON="/c/Python314/python.exe"
# Examples:
#   PYTHON="/c/Python312/python.exe"
#   PYTHON="/c/Python311/python.exe"
#   PYTHON="python3"   # if python3 is on your PATH
# ---------------------------------------------------------------

input=$(cat)

PY='
import sys, json
try:
    d = json.loads(sys.argv[1])
    cw = d.get("context_window", {})
    m  = d.get("model", {})
    ws = d.get("workspace", {})
    print(cw.get("used_percentage",  "") or "")
    print(cw.get("remaining_percentage", "") or "")
    print(m.get("display_name", "") or "")
    print(ws.get("current_dir", "") or "")
except:
    print(""); print(""); print(""); print("")
'

mapfile -t parsed < <("$PYTHON" -c "$PY" "$input" 2>/dev/null | tr -d '\r')
used="${parsed[0]}"
model="${parsed[2]}"
cwd="${parsed[3]}"

dir=$(basename "$cwd")

if [[ "$used" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
  pct=${used%.*}

  if   (( pct >= 90 )); then color="\033[0;31m"   # red
  elif (( pct >= 50 )); then color="\033[0;33m"   # yellow
  else                        color="\033[0;32m"   # green
  fi
  reset="\033[0m"

  # 20-character progress bar
  filled=$(( pct * 20 / 100 ))
  empty=$(( 20 - filled ))
  bar=""
  for (( i=0; i<filled; i++ )); do bar+="█"; done
  for (( i=0; i<empty;  i++ )); do bar+="░"; done

  ctx_part="${color}[${bar}] ${pct}%${reset}"
else
  ctx_part="[░░░░░░░░░░░░░░░░░░░░] --%"
fi

model_part="${model:+  ${model}}"
dir_part="${dir:+  ${dir}}"

printf "%b%s%s\n" "$ctx_part" "$model_part" "$dir_part"
