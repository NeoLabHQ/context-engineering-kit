#!/usr/bin/env bash
# Starts the Orca server. Runs INSIDE the container: lib.sh installs it as
# ~/.config/sandbox/on-start.sh, which the image runs on every container start,
# and also calls it directly on create and resume.
#
# Exits 0 once the server answers and RECIPE_FILE holds its recipe JSON. Safe to
# run at any time, also concurrently: a healthy server is left alone.
set -euo pipefail

RECIPE_FILE=/tmp/orca-recipe.json
SERVE_LOG=/tmp/orca-serve.log
server_dir="$HOME/.local/orca-server"
repo="${ORCA_REPO_ROOT:?ORCA_REPO_ROOT not set}"
port="${ORCA_SERVE_PORT:?ORCA_SERVE_PORT not set}"

# On resume, the container-start hook and lib.sh both get here.
exec 9>/tmp/orca-serve.lock
flock -w 120 9 || { echo "another start of orca serve is stuck" >&2; exit 1; }

# Any HTTP answer will do (the server replies 404 to /). /tmp survives a
# container restart, so the recipe file alone proves nothing.
if [ -s "$RECIPE_FILE" ] && curl -s -o /dev/null --max-time 3 "http://127.0.0.1:$port/"; then
  echo "orca serve is already running" >&2
  exit 0
fi

# A server that hangs would keep the port and the profile lock.
server_pattern="$server_dir/orcad/orcad-server.js"
if pkill -f "$server_pattern"; then
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    pgrep -f "$server_pattern" >/dev/null || break
    sleep 1
  done
  pkill -KILL -f "$server_pattern" || true
fi

cd "$repo"
# Repairs the claude symlink when another container updated the shared volume.
if [ -x /opt/devcontainer/setup.sh ]; then /opt/devcontainer/setup.sh 9>&-; fi

rm -f "$RECIPE_FILE"
# The launcher returns after the server has printed its recipe JSON, or fails
# after 60 seconds. The server keeps running, so it must not inherit the lock.
"$server_dir/bin/orca-ide" serve \
  --port "$port" \
  --project-root "$repo" \
  --pairing-address 127.0.0.1 \
  --recipe-json </dev/null >"$RECIPE_FILE" 2>"$SERVE_LOG" 9>&-
