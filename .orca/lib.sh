# shellcheck shell=bash
# Shared helpers for the Orca "devcontainer" per-workspace recipe.
# Runs on the HOST (your desktop). Needs: docker, the devcontainer CLI, node.
# stdout is reserved for the final recipe JSON; everything else goes to stderr.

set -euo pipefail

# Dev container config for Orca workspaces: .devcontainer/orca/devcontainer.json
# when present (so .devcontainer/devcontainer.json can stay your plain one for
# `just sandbox`), otherwise .devcontainer/devcontainer.json.
config_rel() {
  if [ -f "$1/.devcontainer/orca/devcontainer.json" ]; then
    printf '%s' .devcontainer/orca/devcontainer.json
  else
    printf '%s' .devcontainer/devcontainer.json
  fi
}
ID_LABEL="orca.vm.instance"
REMOTE_USER="vscode"
ORCA_SERVER_DIR="/home/${REMOTE_USER}/.local/orca-server"
RECIPE_FILE="/tmp/orca-recipe.json"
SERVE_LOG="/tmp/orca-serve.log"
SERVE_PID="/tmp/orca-serve.pid"

# Orca shows a recipe's stderr live as the new workspace's provisioning log
# (stdout is hidden because it carries the pairing code), so all progress goes
# to stderr.
log() { printf '[orca-devcontainer %s] %s\n' "$(date +%H:%M:%S)" "$*" >&2; }

# Fail fast with a clear message when Orca's environment lacks a tool (a GUI
# app's PATH is often shorter than your terminal's).
require_tools() {
  local t missing=0
  for t in docker devcontainer node; do
    command -v "$t" >/dev/null 2>&1 || { log "missing '$t' on PATH ($PATH)"; missing=1; }
  done
  [ "$missing" -eq 0 ] || { log "install it or add its folder to PATH for Orca"; return 1; }
}

json_get() { # json_get '<json>' 'a.b.c'
  node -e 'let v=JSON.parse(process.argv[1]);for(const k of process.argv[2].split("."))v=v?.[k];process.stdout.write(v==null?"":String(v))' "$1" "$2"
}

free_port() {
  node -e 'const s=require("net").createServer();s.listen(0,"127.0.0.1",()=>{process.stdout.write(String(s.address().port));s.close()})'
}

# Variables the dev container copies from this script's environment
# (containerEnv uses ${localEnv:...}). Orca starts recipe scripts with ITS
# environment, which can lack exports from your shell rc files; your justfile
# ran from a terminal, so it always had them.
FORWARDED_VARS=(CLAUDE_CODE_OAUTH_TOKEN ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN ANTHROPIC_BASE_URL CONTEXT7_API_KEY)

# Fill any missing forwarded variable from your login shell. Values are never
# printed.
load_shell_env() {
  local missing=() v line name val shell="${SHELL:-/bin/zsh}" script=""
  for v in "${FORWARDED_VARS[@]}"; do
    [ -n "${!v:-}" ] || missing+=("$v")
  done
  if [ "${#missing[@]}" -gt 0 ]; then
    for v in "${missing[@]}"; do
      script+="printf '\\n__ORCA_ENV__%s=%s\\n' '$v' \"\${$v:-}\"; "
    done
    while IFS= read -r line; do
      case "$line" in __ORCA_ENV__*=?*) ;; *) continue ;; esac
      line="${line#__ORCA_ENV__}"; name="${line%%=*}"; val="${line#*=}"
      export "$name=$val"
      log "loaded $name from your login shell ($shell)"
    done < <("$shell" -lic "$script" </dev/null 2>/dev/null || true)
  fi
  if [ -z "${CLAUDE_CODE_OAUTH_TOKEN:-}${ANTHROPIC_API_KEY:-}${ANTHROPIC_AUTH_TOKEN:-}" ]; then
    log "WARNING: no CLAUDE_CODE_OAUTH_TOKEN, ANTHROPIC_API_KEY or ANTHROPIC_AUTH_TOKEN found;"
    log "         Claude in the container will ask you to log in."
  fi
}

dexec() { # dexec <cid> <bash script>
  docker exec -u "$REMOTE_USER" "$1" bash -lc "$2"
}

# Start (or reuse) this workspace's dev container. Prints the container id.
dc_up() {
  local repo="$1" id="$2" out cid
  log "running devcontainer up with $(config_rel "$repo") (first run pulls the image and can take a while)"
  # devcontainer's own progress log goes to stderr and is shown as-is; only its
  # final JSON result on stdout is captured here.
  out="$(devcontainer up \
    --log-level info \
    --workspace-folder "$repo" \
    --config "$repo/$(config_rel "$repo")" \
    --id-label "$ID_LABEL=$id")"
  cid="$(json_get "$(printf '%s\n' "$out" | tail -n1)" containerId)"
  [ -n "$cid" ] || { log "devcontainer up returned no containerId: $out"; return 1; }
  log "container ready: ${cid:0:12}"
  printf '%s' "$cid"
}

find_container() { # by instance label, including stopped ones
  docker ps -aq --filter "label=$ID_LABEL=$1" | head -n1
}

# Install the server-only Orca build (orcad, no GTK/Xvfb) once per container.
ensure_orca_server() {
  if dexec "$1" "[ -x '$ORCA_SERVER_DIR/bin/orca-ide' ]"; then
    log "Orca server already installed in container"
    return 0
  fi
  log "downloading Orca server into container (about 60 MB)"
  dexec "$1" "
    set -euo pipefail
    arch=\$(uname -m | sed 's/x86_64/x64/; s/aarch64/arm64/')
    base=https://github.com/stablyai/orca/releases/latest/download
    tmp=\$(mktemp -d); cd \"\$tmp\"
    curl -fsSL --retry 3 -O \"\$base/orca-server-linux-\$arch.tar.gz\" -O \"\$base/orca-server-sha256sums.txt\"
    echo \"downloaded \$(du -h orca-server-linux-\$arch.tar.gz | cut -f1), verifying checksum\"
    sha256sum --check --ignore-missing orca-server-sha256sums.txt
    mkdir -p '$ORCA_SERVER_DIR'
    tar -xzf \"orca-server-linux-\$arch.tar.gz\" -C '$ORCA_SERVER_DIR' --strip-components=1
    rm -rf \"\$tmp\"
  " >&2
  log "Orca server installed"
}

# What your original setup got from the image's postStartCommand and shell rc
# hooks: setup.sh (mise/devbox install, MCP registration, claude symlink
# repair). `devcontainer up` already runs it on create; `docker start` on
# resume does not, and orca serve's non-interactive shells skip the rc hooks,
# so run it here (it is idempotent). Then make sure ~/.claude.json still says
# onboarding is done, which a token-only login needs to skip the login screen.
prepare_container() {
  local cid="$1" repo="$2"
  log "running sandbox setup (setup.sh) in container"
  dexec "$cid" "cd '$repo' && { [ -x /opt/devcontainer/setup.sh ] && /opt/devcontainer/setup.sh || true; }" >&2
  dexec "$cid" '
    f="$HOME/.claude.json"; tmp="$(mktemp)"
    if [ -f "$f" ]; then jq ". + {hasCompletedOnboarding: true}" "$f" >"$tmp"
    else jq -n "{hasCompletedOnboarding: true}" >"$tmp"; fi && mv "$tmp" "$f"
  ' >&2 || log "could not update ~/.claude.json"
  if dexec "$cid" '[ -n "${CLAUDE_CODE_OAUTH_TOKEN:-}${ANTHROPIC_API_KEY:-}${ANTHROPIC_AUTH_TOKEN:-}" ]'; then
    log "Claude credentials are set in the container"
  else
    log "WARNING: the container has no Claude credentials in its environment."
    log "         Delete this workspace and create it again after fixing that."
  fi
}

# Orca's default workspace folder on a server is under ~/orca/workspaces, which
# would live only inside the container. Point it at the worktrees folder, which
# sits next to the repo (not inside it) and is bind-mounted at the same path as
# on the host. Worktrees survive the container, don't show up in the main
# checkout, and open fine from the host (git records the real path).
link_workspace_dir() {
  local cid="$1" wt_dir="$2"
  log "linking Orca workspace folder to $wt_dir"
  dexec "$cid" "
    set -euo pipefail
    mkdir -p ~/orca
    if [ ! -L ~/orca/workspaces ]; then
      rmdir ~/orca/workspaces 2>/dev/null || true
      ln -sfn '$wt_dir' ~/orca/workspaces
    fi
  " >&2
}

# Start `orca-ide serve` in the container and print the recipe JSON.
# While waiting, new lines from the server's log are forwarded to stderr.
start_orca_serve() {
  local cid="$1" repo="$2" port="$3" json="" shown=0 total waited=0 limit=180
  log "starting orca serve on 127.0.0.1:$port"
  dexec "$cid" "[ -f '$SERVE_PID' ] && kill \$(cat '$SERVE_PID') 2>/dev/null; sleep 1; rm -f '$RECIPE_FILE' '$SERVE_PID' '$SERVE_LOG'; true"
  docker exec -d -u "$REMOTE_USER" "$cid" bash -lc "
    cd '$repo'
    echo \$\$ >'$SERVE_PID'
    exec '$ORCA_SERVER_DIR/bin/orca-ide' serve \
      --port '$port' \
      --project-root '$repo' \
      --pairing-address 127.0.0.1 \
      --recipe-json >'$RECIPE_FILE' 2>'$SERVE_LOG'"
  while [ "$waited" -lt "$limit" ]; do
    total="$(dexec "$cid" "wc -l <'$SERVE_LOG' 2>/dev/null || echo 0" | tr -d ' ')"
    if [ "${total:-0}" -gt "$shown" ]; then
      dexec "$cid" "sed -n '$((shown + 1)),${total}p' '$SERVE_LOG'" | sed 's/^/  [orca serve] /' >&2 || true
      shown="$total"
    fi
    json="$(dexec "$cid" "cat '$RECIPE_FILE' 2>/dev/null" || true)"
    if [ -n "$json" ] && node -e 'JSON.parse(process.argv[1])' "$json" 2>/dev/null; then
      log "orca serve is ready; Orca will pair with it now"
      node -e '
        const r=JSON.parse(process.argv[1]);
        r.userData={provider:"devcontainer",resourceId:process.argv[2],port:Number(process.argv[3])};
        process.stdout.write(JSON.stringify(r)+"\n")' "$json" "$cid" "$port"
      return 0
    fi
    if ! dexec "$cid" "kill -0 \$(cat '$SERVE_PID' 2>/dev/null || echo 0) 2>/dev/null"; then
      log "orca serve exited before it was ready; full log:"
      dexec "$cid" "cat '$SERVE_LOG'" >&2 || true
      return 1
    fi
    sleep 1
    waited=$((waited + 1))
    [ $((waited % 15)) -eq 0 ] && log "still waiting for orca serve (${waited}s)"
  done
  log "timed out after ${limit}s waiting for orca serve; full log:"
  dexec "$cid" "cat '$SERVE_LOG'" >&2 || true
  return 1
}

payload_resource_id() { json_get "$1" recipeResult.userData.resourceId; }
