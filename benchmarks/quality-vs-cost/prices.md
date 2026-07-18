# Prices — dated & sourced

All costs in this benchmark are computed from these rates. Verified **2026-07-18** against
each provider's list price *and* OpenRouter — identical to the cent. FX: **₹96 / $1**.

| Model | Route | $/M input | $/M output | ₹/M input | ₹/M output | Source |
|---|---|---|---|---|---|---|
| `gpt-5.6-sol` | OpenAI | $5 | $30 | 480 | 2,880 | [OpenAI API pricing](https://developers.openai.com/api/docs/models/gpt-5.6-sol) |
| `claude-fable-5` | Anthropic | $10 | $50 | 960 | 4,800 | [Anthropic pricing](https://platform.claude.com/docs/en/about-claude/pricing) · [OpenRouter](https://openrouter.ai/anthropic/claude-fable-5) |
| `kimi-k3` | Moonshot | $3 | $15 | 288 | 1,440 | [Kimi API balance/pricing](https://platform.moonshot.ai/docs/api) · [OpenRouter](https://openrouter.ai/moonshotai/kimi-k3) |

These match the live BharatRouter catalog (`GET /v1/models` → `pricing_inr_per_mtok`) exactly,
so the ₹ figures in the results reflect what the gateway would bill (BYOK requests bill ₹0 on
BR; the harness computes the "would-be" cost from real token counts × the rate above).

**Caching note:** Fable and Kimi offer a 90% prompt-caching discount on *input* tokens
($10→$1, $3→$0.30). This benchmark does **not** cache — each request is independent, applied
equally to all models — and it wouldn't change the ranking anyway: cost here is dominated by
**output** tokens, which caching never discounts.
