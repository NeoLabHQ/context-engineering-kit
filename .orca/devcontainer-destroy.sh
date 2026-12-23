#!/usr/bin/env bash
# Orca recipe: destroy. Removes the container. The repo and worktrees folder on the
# host are left alone.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

payload="$(cat)"
cid="$(payload_resource_id "$payload")"
if [ -z "$cid" ]; then
  # create never returned a result: find the container by its instance label.
  instance="$(json_get "$payload" instanceId)"
  instance="${instance:-${ORCA_VM_INSTANCE_ID:-}}"
  [ -n "$instance" ] || { log "no resourceId or instanceId in payload"; exit 1; }
  cid="$(find_container "$instance")"
  [ -n "$cid" ] || { log "no container for instance $instance; nothing to remove"; exit 0; }
fi
log "removing container ${cid:0:12}"
docker rm -f "$cid" >/dev/null
