"""Kimi K3 through BharatRouter — a 'does it route?' check.

Kimi K3 (Moonshot AI) is BYOK-only on BharatRouter: it serves on *your* Moonshot
key, never a shared platform key. There are two ways to supply it:

  1. Per-request  — pass `upstream_key` in the body (shown here). Good for scripts.
  2. Dashboard    — save your Moonshot key once under Provider keys -> Moonshot,
                    then a plain `model="kimi-k3"` call routes with no extra field.
                    Coding agents (OpenCode / Claude Code / Codex) need THIS one,
                    because they send a fixed request shape and can't inject
                    `upstream_key` per call.

Run this first to confirm K3 routes before you launch a full tool-calling agent.

Env:
  BHARATROUTER_API_KEY   br-...           (required)
  MOONSHOT_API_KEY       sk-...           (optional — if set, sent as upstream_key)

Run: python recipes/13-kimi-k3-coding-agents/main.py
"""
import os
from openai import OpenAI
from dotenv import load_dotenv

load_dotenv()

client = OpenAI(
    base_url=os.getenv("BHARATROUTER_BASE_URL", "https://api.bharatrouter.com/v1"),
    api_key=os.environ["BHARATROUTER_API_KEY"],
)

# BharatRouter-specific fields ride in extra_body and are stripped before forwarding.
extra = {}
if os.getenv("MOONSHOT_API_KEY"):
    extra["upstream_key"] = os.environ["MOONSHOT_API_KEY"]
# else: rely on the Moonshot key you saved on the dashboard (BYOK).

resp = client.chat.completions.create(
    model="kimi-k3",
    # Thinking mode is always on and consumes reasoning tokens first — give it room,
    # or a tiny cap gets eaten before any visible content appears.
    max_tokens=800,
    messages=[{"role": "user", "content": (
        "In 3-4 lines, write a Python function `is_palindrome(s)` that ignores case "
        "and non-alphanumeric characters, and show one example call."
    )}],
    extra_body=extra,
)

msg = resp.choices[0].message
print(f"[{resp.model}]\n{msg.content}")

# K3 also returns its chain of thought separately:
reasoning = getattr(msg, "reasoning_content", None)
if reasoning:
    print(f"\n--- reasoning ({len(reasoning)} chars) ---")

# Confirm the route: the raw HTTP response carries x-br-provider: moonshot and
# x-br-model: kimi-k3. To drive a full coding agent on K3, see README.md
# (brcode, OpenCode CLI + GUI, Claude Code, Codex CLI).
