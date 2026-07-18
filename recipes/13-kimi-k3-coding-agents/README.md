# 13 · Kimi K3 in your coding agent

Drive **Moonshot's Kimi K3** (2.8T open MoE, 1M context, always-on reasoning, native
vision) from whichever coding agent you like — all through one BharatRouter key.

Companion to the blog post:
[Kimi K3 in your coding agent — four ways through BharatRouter](https://bharatrouter.com/blog/kimi-k3-coding-agents).

## The one prerequisite — BYOK

On BharatRouter `kimi-k3` is **BYOK-only**: it serves on *your* Moonshot key, never a
shared platform key. Two ways to supply it:

| Way | How | Use it for |
|---|---|---|
| Per-request | `upstream_key` field in the JSON body | scripts, the raw API (`main.py`) |
| Dashboard | save once under [Provider keys → Moonshot](https://bharatrouter.com/dashboard#provider-keys) | **coding agents** (they can't inject a per-request field) |

Also grab a [BharatRouter key](https://bharatrouter.com/login) (`br-…`). BYOK inference
debits ₹0 from your BharatRouter balance — you pay Moonshot on your own key.

## Files

| File | What |
|---|---|
| `main.py` | "does it route?" check — the raw call, with the per-request `upstream_key` path |
| `opencode.json` | OpenCode provider block (CLI **and** desktop GUI) |
| `codex-config.toml` | `~/.codex/config.toml` — Codex CLI on K3 via the Responses API |
| `claude-code.env` | `ANTHROPIC_*` env — the real `claude` CLI on K3 |
| `setup.sh` | **keyless** installer: prompts for the `br-` key, stores it 0600, wires `opencode.json` — the key is never embedded |
| `launchagent.sh` | macOS: make the key visible to the Dock-launched OpenCode GUI |

## Quick start

```bash
pip install -r ../../requirements.txt
export BHARATROUTER_API_KEY="br-…"
export MOONSHOT_API_KEY="sk-…"          # optional; else save it on the dashboard
python main.py                          # confirm K3 routes
```

### brcode (one command)
```bash
brew install bharatrouter/tap/brcode
brcode login && brcode init
brcode model kimi-k3
brcode                 # OpenCode front-end · or: brcode claude
```

### OpenCode — CLI
```bash
cp opencode.json ~/.config/opencode/opencode.json
export BHARATROUTER_API_KEY="br-…"
opencode
```

### OpenCode — desktop GUI (macOS)
The GUI is launched by Finder/Dock, which **doesn't read your shell rc** — so
`{env:BHARATROUTER_API_KEY}` resolves empty and the app 401s. Wire it once:
```bash
bash setup.sh          # keyless: prompts + stores the br- key 0600, writes the config
bash launchagent.sh    # exports the key for GUI apps at login
# fully quit + relaunch OpenCode → it now routes Kimi K3
```
(Or just launch OpenCode from a terminal that has the key sourced.)

### Claude Code
```bash
# edit claude-code.env with your br- key, then:
source claude-code.env
claude
```

### Codex CLI
```bash
cp codex-config.toml ~/.codex/config.toml
export BHARATROUTER_API_KEY="br-…"
codex
```

## Notes

- **Give it room:** thinking mode is always on and spends reasoning tokens first —
  use `max_tokens ≥ 400` (800+ for real edits), or a tiny cap gets eaten before any
  visible content.
- **Confirm the route:** response headers read `x-br-provider: moonshot` and
  `x-br-model: kimi-k3`.
- **Cheaper Kimi:** swap the model id to `kimi-k2.7-code` ($1/$4.40) or `kimi-k2.6`
  ($0.95/$4.00) in any config — a fraction of K3's $3/$15 and served by more hosts.
