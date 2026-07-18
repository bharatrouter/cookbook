#!/usr/bin/env bash
# setup.sh — point the OpenCode coding agent (CLI or desktop GUI) at Kimi K3
# through BharatRouter. NO KEY IS EMBEDDED anywhere: this script PROMPTS for the
# keys, stores the br- key 0600, saves the Moonshot key server-side via BYOK, and
# writes a config that only references the key as {env:BHARATROUTER_API_KEY}.
#
# UX — two keys, asked in order, only when actually needed:
#   Step 1  BharatRouter key (br-…)  — asked first; env var / keyfile reused if present
#   Step 2  Moonshot key (sk-…)      — asked ONLY if kimi-k3 isn't already routing
#   Step 3  write opencode.json       — env-reference, never the secret
#   Step 4  GUI note (macOS)          — how to make the key visible to the desktop app
#
# Usage:  bash setup.sh
set -euo pipefail

API="https://api.bharatrouter.com"
KEYFILE="$HOME/.config/bharatrouter/env"
OC_CFG_DIR="$HOME/.config/opencode"
OC_CFG="$OC_CFG_DIR/opencode.json"
MODEL="${BHARATROUTER_MODEL:-kimi-k3}"

grn=$'\033[32m'; red=$'\033[31m'; yel=$'\033[33m'; dim=$'\033[2m'; bld=$'\033[1m'; z=$'\033[0m'
ok(){ printf '%s✓%s %s\n' "$grn" "$z" "$*"; }
info(){ printf '%s»%s %s\n' "$dim" "$z" "$*"; }
die(){ printf '%s✗%s %s\n' "$red" "$z" "$*" >&2; exit 1; }

command -v opencode >/dev/null 2>&1 || die "OpenCode not found — install it first: https://opencode.ai/docs"

# does kimi-k3 route right now? (200 = yes; anything else = needs the Moonshot key)
k3_routes(){ # $1 = br key
  curl -s -o /dev/null -w '%{http_code}' -m 20 "$API/v1/chat/completions" \
    -H "Authorization: Bearer $1" -H "Content-Type: application/json" \
    -d '{"model":"kimi-k3","max_tokens":8,"messages":[{"role":"user","content":"hi"}]}' 2>/dev/null || echo 000
}

# ---- Step 1: BharatRouter key (asked FIRST) --------------------------------
say_step(){ printf '\n%s%s%s\n' "$bld" "$*" "$z"; }
say_step "Step 1/4 · BharatRouter key"
key="${BHARATROUTER_API_KEY:-}"
[ -z "$key" ] && [ -f "$KEYFILE" ] && key="$(sed -n 's/.*BHARATROUTER_API_KEY="\(.*\)".*/\1/p' "$KEYFILE" | head -1)"
if [ -n "$key" ]; then
  info "reusing key from ${BHARATROUTER_API_KEY:+environment}${BHARATROUTER_API_KEY:-$KEYFILE}"
else
  info "get one at $API/login (new orgs get ₹100 credit), then paste it below"
  printf 'BharatRouter key (br-…): '
  read -rs key; echo
fi
case "$key" in br-*) ;; *) die "that doesn't look like a br- key";; esac

code="$(curl -s -o /dev/null -w '%{http_code}' -m 12 "$API/v1/models" -H "Authorization: Bearer $key" || echo 000)"
[ "$code" = "200" ] || die "key rejected by $API (HTTP $code) — check/rotate it (Zscaler on?)"
mkdir -p "$(dirname "$KEYFILE")"
printf 'export BHARATROUTER_API_KEY="%s"\n' "$key" > "$KEYFILE"; chmod 600 "$KEYFILE"
ok "key verifies · stored 0600 at $KEYFILE (never written into any config)"

# ---- Step 2: Moonshot key (asked ONLY if K3 doesn't route yet) --------------
say_step "Step 2/4 · Moonshot key (BYOK for kimi-k3)"
printf 'checking whether kimi-k3 already routes on your org… '
rc="$(k3_routes "$key")"
if [ "$rc" = "200" ]; then
  ok "already routing — Moonshot key present, nothing to do"
else
  echo "not yet ($rc)"
  info "kimi-k3 is BYOK — it serves on YOUR Moonshot key. Paste it to save it on your org."
  info "(skip with Enter if you'll add it later at $API/dashboard#provider-keys)"
  printf 'Moonshot key (sk-…): '
  read -rs mkey; echo
  if [ -n "$mkey" ]; then
    bc="$(curl -s -o /dev/null -w '%{http_code}' -m 20 -X PUT "$API/me/byok/moonshot" \
          -H "Authorization: Bearer $key" -H "Content-Type: application/json" \
          -d "{\"key\":\"$mkey\",\"label\":\"kimi-k3\"}" 2>/dev/null || echo 000)"
    case "$bc" in
      200|201) [ "$(k3_routes "$key")" = "200" ] && ok "Moonshot key saved · kimi-k3 routes" || printf '%s!%s saved, but K3 still not routing — check the key\n' "$yel" "$z" ;;
      403) printf '%s!%s this br- key can'\''t save org keys (need an OWNER key). Save the Moonshot key in the dashboard instead: %s/dashboard#provider-keys\n' "$yel" "$z" "$API" ;;
      400) die "Moonshot rejected that key — check it" ;;
      *)   printf '%s!%s could not save (HTTP %s) — add it via the dashboard: %s/dashboard#provider-keys\n' "$yel" "$z" "$bc" "$API" ;;
    esac
  else
    info "skipped — add it later, then re-run: bash setup.sh"
  fi
fi

# ---- Step 3: opencode.json (env reference — no secret on disk) ---------------
say_step "Step 3/4 · OpenCode config"
mkdir -p "$OC_CFG_DIR"
cat > "$OC_CFG" <<JSON
{
  "\$schema": "https://opencode.ai/config.json",
  "provider": {
    "bharatrouter": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "BharatRouter",
      "options": {
        "baseURL": "$API/v1",
        "apiKey": "{env:BHARATROUTER_API_KEY}"
      },
      "models": { "$MODEL": { "name": "Kimi K3" } }
    }
  },
  "model": "bharatrouter/$MODEL"
}
JSON
ok "wrote $OC_CFG  (model: bharatrouter/$MODEL)"

# ---- Step 4: launch ---------------------------------------------------------
say_step "Step 4/4 · Launch"
cat <<EOF
${bld}CLI${z}          source "$KEYFILE" && opencode
${bld}Desktop GUI${z}  Dock/Finder-launched apps don't read your shell rc, so
             {env:BHARATROUTER_API_KEY} resolves empty and the app 401s. Fix once:
               bash launchagent.sh        # exports the key for GUI apps at login
             then fully quit + relaunch OpenCode. (Or launch it from a terminal
             that has the key sourced.)
EOF
ok "done"
