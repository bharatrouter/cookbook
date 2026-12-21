"""Use a saved provider key or pass one per request.

List CoreWeave models with python recipes/07-byok/main.py --list-models wandb.
"""
import argparse
import os

import requests
from dotenv import load_dotenv
from openai import OpenAI

parser = argparse.ArgumentParser(description=__doc__)
mode = parser.add_mutually_exclusive_group()
mode.add_argument("--list-models", metavar="PROVIDER", help="List models discovered for a saved key and exit")
mode.add_argument("--saved-key", action="store_true", help="Use the saved key even if an upstream key is set")
args = parser.parse_args()

load_dotenv()
BASE = os.getenv("BHARATROUTER_BASE_URL", "https://api.bharatrouter.com/v1")
KEY = os.environ["BHARATROUTER_API_KEY"]

if args.list_models:
    root = BASE.rstrip("/").removesuffix("/v1")
    response = requests.get(
        f"{root}/me/byok/{args.list_models}/models",
        headers={"Authorization": f"Bearer {KEY}"},
        timeout=30,
    )
    response.raise_for_status()
    models = response.json()["models"]
    if not models:
        raise SystemExit("No models found. Save or test the provider key in Key Vault.")
    print(*models, sep="\n")
    raise SystemExit(0)

model = os.environ.get("BHARATROUTER_MODEL")
upstream = os.environ.get("BHARATROUTER_UPSTREAM_KEY")
if not model:
    parser.error("Set BHARATROUTER_MODEL to a model ID.")
if not args.saved_key and not upstream:
    parser.error("Set BHARATROUTER_UPSTREAM_KEY or use --saved-key.")

client = OpenAI(base_url=BASE, api_key=KEY)
resp = client.chat.completions.create(
    model=model,
    messages=[{"role": "user", "content": "One-line release note for v0.6."}],
    extra_body=None if args.saved_key else {"upstream_key": upstream},
)
print("served by:", resp.model)
print(resp.choices[0].message.content)
