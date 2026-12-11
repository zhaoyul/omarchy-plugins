#!/usr/bin/env bash
set -euo pipefail

# Emits one TSV line per configured project:
# name \t window \t cwd \t running(0/1) \t session_title \t updated_ago

session="maki"
# name|window|cwd
projects=(
  "agent|zhenggong-agent|$HOME/sandbox/zhenggong-agent"
  "old-app|old-app|$HOME/sandbox/zhegngong-old-app"
)

has_tmux=0
command -v tmux >/dev/null 2>&1 && has_tmux=1

sessions_json='[]'
if command -v maki >/dev/null 2>&1; then
  sessions_json=$(maki session list --global --json 2>/dev/null || echo '[]')
fi
now=$(date +%s)

is_running_cwd() {
  local cwd="$1"
  while read -r p; do
    [[ -n "$p" ]] || continue
    if [[ "$(readlink -f "/proc/$p/cwd" 2>/dev/null || true)" == "$cwd" ]]; then
      return 0
    fi
  done < <(ps -eo pid=,args= | awk '$2=="maki" {print $1}')
  return 1
}

for entry in "${projects[@]}"; do
  IFS='|' read -r name window cwd <<<"$entry"
  running=0

  if [[ $has_tmux -eq 1 ]] && tmux has-session -t "$session" 2>/dev/null; then
    if tmux list-windows -t "$session" -F '#{window_name}' 2>/dev/null | grep -Fxq "$window"; then
      pane_pid=$(tmux list-panes -t "$session:$window" -F '#{pane_pid}' 2>/dev/null | head -n1 || true)
      if [[ -n "${pane_pid:-}" ]] && pgrep -P "$pane_pid" -x maki >/dev/null 2>&1; then
        running=1
      elif [[ -n "${pane_pid:-}" ]] && pgrep -P "$pane_pid" -af maki >/dev/null 2>&1; then
        running=1
      fi
    fi
  fi
  if [[ $running -eq 0 ]] && is_running_cwd "$cwd"; then
    running=1
  fi

  meta=$(SESSIONS_JSON="$sessions_json" python3 - "$cwd" "$now" <<'PY'
import json,sys,os
cwd=sys.argv[1]; now=int(sys.argv[2])
try:
    items=json.loads(os.environ.get('SESSIONS_JSON','[]'))
except Exception:
    items=[]
best=None
for it in items:
    if it.get('cwd')==cwd:
        if best is None or int(it.get('updated_at',0))>int(best.get('updated_at',0)):
            best=it
if not best:
    print('(no session)\t--')
    raise SystemExit
title=(best.get('title') or '(untitled)').replace('\t',' ').replace('\n',' ').strip()
age=max(0, now-int(best.get('updated_at',0)))
if age < 60: ago=f"{age}s ago"
elif age < 3600: ago=f"{age//60}m ago"
elif age < 86400: ago=f"{age//3600}h ago"
else: ago=f"{age//86400}d ago"
print(title + '\t' + ago)
PY
)
  title=${meta%%$'\t'*}
  updated_ago=${meta#*$'\t'}

  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$name" "$window" "$cwd" "$running" "$title" "$updated_ago"
done
