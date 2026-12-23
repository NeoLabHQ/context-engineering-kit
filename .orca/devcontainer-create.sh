#!/usr/bin/env bash
# Orca recipe: create. Runs on the host from the repo root.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

require_tools
load_shell_env
repo="$(pwd -P)"
id="${ORCA_VM_INSTANCE_ID:?ORCA_VM_INSTANCE_ID not set}"

# Worktrees go next to the repo, never inside it. Override with
# ORCA_WORKTREES_DIR (absolute path) to put them somewhere else.
ORCA_WORKTREES_DIR="${ORCA_WORKTREES_DIR:-$(dirname "$repo")/$(basename "$repo")-worktrees}"
case "$ORCA_WORKTREES_DIR" in
  /*) ;; *) log "ORCA_WORKTREES_DIR must be an absolute path"; exit 1 ;;
esac
case "$ORCA_WORKTREES_DIR/" in
  "$repo"/*) log "ORCA_WORKTREES_DIR must be outside the repo ($repo)"; exit 1 ;;
esac
mkdir -p "$ORCA_WORKTREES_DIR"
ORCA_WORKTREES_DIR="$(cd "$ORCA_WORKTREES_DIR" && pwd -P)"
export ORCA_WORKTREES_DIR

# Host port == container port, so the pairing address 127.0.0.1:<port> works
# from the host. The devcontainer config reads it via ${localEnv:ORCA_SERVE_PORT}.
ORCA_SERVE_PORT="$(free_port)"
export ORCA_SERVE_PORT

log "starting dev container for workspace $id (port $ORCA_SERVE_PORT)"
cid="$(dc_up "$repo" "$id")" || exit 1
trap 'log "create failed; removing $cid"; docker rm -f "$cid" >/dev/null 2>&1 || true' ERR

ensure_orca_server "$cid"
prepare_container "$cid" "$repo"
link_workspace_dir "$cid" "$ORCA_WORKTREES_DIR"
start_orca_serve "$cid" "$repo" "$ORCA_SERVE_PORT"
