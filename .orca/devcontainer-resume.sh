#!/usr/bin/env bash
# Orca recipe: resume. Restarts the stopped container and orca serve,
# then prints fresh recipe JSON (the pairing code can change).
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_tools
payload="$(cat)"
cid="$(payload_resource_id "$payload")"
[ -n "$cid" ] || { log "no resourceId in lifecycle payload"; exit 1; }

log "starting container ${cid:0:12}"
docker start "$cid" >/dev/null
repo="$(dexec "$cid" 'printf %s "$ORCA_REPO_ROOT"')"
port="$(dexec "$cid" 'printf %s "$ORCA_SERVE_PORT"')"
wt_dir="$(dexec "$cid" 'printf %s "$ORCA_WORKTREES_DIR"')"
[ -n "$repo" ] && [ -n "$port" ] && [ -n "$wt_dir" ] || { log "could not read repo, port or worktrees dir from $cid"; exit 1; }

prepare_container "$cid" "$repo"
link_workspace_dir "$cid" "$wt_dir"
start_orca_serve "$cid" "$repo" "$port"
