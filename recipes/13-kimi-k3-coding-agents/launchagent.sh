#!/usr/bin/env bash
# launchagent.sh — make the BharatRouter key visible to Dock/Finder-launched
# macOS apps (the OpenCode desktop GUI). Finder-launched apps don't source your
# shell rc, so opencode.json's {env:BHARATROUTER_API_KEY} would resolve empty and
# the GUI would 401. This installs a LaunchAgent that, at login, sources your
# 0600 keyfile and `launchctl setenv`s the key for the GUI session.
#
# The secret stays ONLY in ~/.config/bharatrouter/env (0600) — never in the plist.
#
# Usage:  bash launchagent.sh   (then fully quit + relaunch OpenCode)
set -euo pipefail

KEYFILE="$HOME/.config/bharatrouter/env"
PLIST="$HOME/Library/LaunchAgents/com.bharatrouter.env.plist"
[ -f "$KEYFILE" ] || { echo "no keyfile at $KEYFILE — run setup.sh first" >&2; exit 1; }

mkdir -p "$(dirname "$PLIST")"
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>com.bharatrouter.env</string>
  <key>RunAtLoad</key><true/>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>-c</string>
    <string>. "$KEYFILE"; launchctl setenv BHARATROUTER_API_KEY "\$BHARATROUTER_API_KEY"</string>
  </array>
</dict>
</plist>
PLIST

launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"
echo "✓ installed $PLIST — fully quit and relaunch OpenCode to pick up the key"
echo "  verify: launchctl getenv BHARATROUTER_API_KEY"
