#!/usr/bin/env bash
# Orca recipe: suspend. Stops the container; files stay on the host.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

payload="$(cat)"
cid="$(payload_resource_id "$payload")"
[ -n "$cid" ] || { log "no resourceId in lifecycle payload"; exit 1; }
log "stopping container ${cid:0:12}"
docker stop "$cid" >/dev/null
