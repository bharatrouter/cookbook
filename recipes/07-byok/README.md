# Bring your own key (BYOK)

Set `BHARATROUTER_API_KEY` to your BharatRouter key. You can use a provider key saved
in your organization or supply one for a single request.

## Discover CoreWeave Serverless Inference models

In Key Vault, follow the [BYOK setup guide](https://bharatrouter.com/docs/byok) to save a
[CoreWeave Forge key](https://forge.coreweave.com/settings). The [CoreWeave provider](https://www.bharatrouter.com/providers/wandb)
uses the routing ID `wandb` and may appear as **W&B Inference**.

```bash
python recipes/07-byok/main.py --list-models wandb
```

This lists the models discovered for your organization, including IDs outside the
[public catalog](https://bharatrouter.com/models). Saving or testing the key refreshes
the list. Listing models sends no chat request.

Copy a returned ID, including both the gateway and publisher prefixes. For example,
if your list includes `wandb/Qwen/Qwen4-35B-A3B`, run the following command.

```bash
BHARATROUTER_MODEL=wandb/Qwen/Qwen4-35B-A3B python recipes/07-byok/main.py --saved-key
```

The `--saved-key` option uses the organization's key even if `BHARATROUTER_UPSTREAM_KEY` is set.

## Supply a key per request

Set `BHARATROUTER_MODEL` and `BHARATROUTER_UPSTREAM_KEY` in your environment.
The default command passes the provider key in `upstream_key` for this call.

```bash
python recipes/07-byok/main.py
```

**Web version:** https://bharatrouter.com/cookbook/byok
