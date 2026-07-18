# Quality × Cost — frontier models, priced per correct answer

A reproducible benchmark of three frontier models — **GPT-5.6 Sol**, **Claude Fable 5** and
**Kimi K3** — run entirely through the BharatRouter gateway (one endpoint, one `br-` key) and
scored on two axes at once: **how often they're right**, and **how many rupees each _correct
answer_ costs**.

Companion to the blog post:

- [The cheapest token isn't the cheapest answer](https://bharatrouter.com/blog/cheapest-token-cheapest-answer) *(Part 1 — single-turn)*
- Part 2 (agentic, coming): the same models inside a real coding harness.

**The full runnable harness is its own repo:** **https://github.com/bharatrouter/br-model-eval**
— clone it, add your `br-` key, `make half`. Everything below comes straight out of its
`results/summary.json` (also mirrored in [`assets/`](./assets)).

![The cheapest token isn't the cheapest answer](./assets/hero.png)

## What it measures

Five axes, each a **standard public benchmark**, each graded **deterministically — no
LLM-as-judge anywhere**, so anyone re-running gets the same numbers:

| Axis | Benchmark | Grading |
|---|---|---|
| Coding | HumanEval | execute the model's code against hidden tests |
| Math | AIME 2025 (paper I) | exact integer |
| Indic | Global-MMLU (Hindi) | exact multiple-choice letter |
| Long-context | synthetic needle-in-haystack | exact number in a long document |
| Instruction-following | IFEval | programmatic constraint checks |

- **Quality** — accuracy with a **Wilson 95% CI**; gaps inside the interval are ties.
- **Cost** — **₹ per correct answer**, computed from *realized-route* token counts (BYOK bills
  ₹0 on the gateway, so the harness computes the true cost from the dated
  [`prices.md`](./prices.md)).
- **Reliability** — timeouts are reported as their own failure mode, **never** as wrong answers.
- Every row records its realized `x-br-provider`; failover is allowed but never blended silently.

## Headline

| Model | Accuracy (95% CI) | ₹ / correct | Median TTFT | Throughput |
|---|---|---|---|---|
| **GPT-5.6 Sol** | **95.3%** [91–97] | **₹1.43** | 40.5 s | 120 tok/s |
| Kimi K3 (open-weight) | 92.1% [87–95] | ₹2.01 | 30.9 s | 46 tok/s |
| Claude Fable 5 | 86.3% [81–90] | ₹4.68 | 35.9 s | 85 tok/s |

**Sol wins both axes** — most accurate and cheapest per correct answer. **The open-weight Kimi
K3 beats Claude Fable 5** on both quality and cost.

### The cheapest token isn't the cheapest answer

Kimi has the **cheapest tokens** of the three ($3/$15 per M vs Sol's $5/$30) — yet costs
*more* per correct answer. Why: verbosity. You pay per token but buy correct answers, and Kimi
thinks out loud.

| | median output / answer | reasoning share | total output tokens |
|---|---|---|---|
| GPT-5.6 Sol | **80** | ~48% | 42,861 |
| Claude Fable 5 | 183 | — | 57,328 |
| Kimi K3 | **350** | **82%** | 183,716 |

Kimi emits **4.3× more output than Sol**, most of it hidden reasoning it still pays for. **For
reasoning models, token efficiency beats token price.** (Caching gives 90% off *input* on Fable
and Kimi, but the cost here is output-dominated, which caching never discounts.)

## Replicate it

```bash
git clone https://github.com/bharatrouter/br-model-eval && cd br-model-eval
cp .env.example .env          # your br- key — the ONLY secret; provider keys stay in BR's BYOK vault
make datasets                 # fetch HumanEval, AIME-2025, Global-MMLU-Hindi, IFEval + build needles
make preflight                # funding canary — aborts if any model is dry
make half                     # the full run
make metrics && make charts   # -> results/summary.json + a self-contained report.html
```

## Integrity

Three measurement artifacts were found in the first run and fixed before these numbers —
each would have produced a wrong, plausible-looking result:

1. **Code grader dropped HumanEval's stub imports** → correct terse code failed `NameError`
   (Sol coding 71% → 95%).
2. **Needle prompt tripped Anthropic's content filter** ("secret access code" framing) →
   Fable 0% → 93% after reframing to benign fact-retrieval.
3. **300 s timeout counted as wrong answers** → reasoning models were killed mid-thought on
   hard AIME; raised to 10 min.

Full write-up and raw per-request data:
[github.com/bharatrouter/br-model-eval](https://github.com/bharatrouter/br-model-eval).
