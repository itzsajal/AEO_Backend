# send-prompts helper

This repository contains `scripts/send_prompts.js`, a small Node.js helper to send many prompts to multiple LLM providers (OpenAI, Google Generative API / Gemini, and a Perplexity adapter stub).

Quick summary
- Read prompts from `prompts.txt` (one prompt per line) or auto-generate N prompts via `--generate=N`.
- Send each prompt to one or more providers and append results to a JSONL file (default `out.jsonl`).

Environment variables
- `OPENAI_API_KEY` — required to use the OpenAI adapter
- `OPENAI_MODEL` — optional, default `gpt-4o-mini`
- `GOOGLE_API_KEY` — required for Google's Generative API adapter
- `GOOGLE_MODEL` — optional, default `models/text-bison-001`
-- `PERPLEXITY_API_KEY` — required for Perplexity adapter (if using Perplexity or another provider behind a compatible endpoint)
-- `PERPLEXITY_ENDPOINT` — required: full URL of the Perplexity (or custom) endpoint that accepts POST JSON { prompt }
-- `PERPLEXITY_RESPONSE_PATH` — optional: dot-separated path within the JSON response to the text (e.g. "data.answer.text"). If not set the script will try common response shapes.

Install

Open PowerShell and run:

```powershell
cd 'd:\aeo\AEO _CODE_BACKEND'
npm install
```

Run examples

Generate and send 150 auto-generated prompts to all providers with 4 concurrent requests:

```powershell
$env:OPENAI_API_KEY = 'sk-...'
$env:GOOGLE_API_KEY = 'YOUR_GOOGLE_API_KEY'
npm run send-prompts -- --generate=150 --parallel=4
```

Read prompts from `prompts.txt` and send only to OpenAI:

```powershell
$env:OPENAI_API_KEY = 'sk-...'
npm run send-prompts -- --input=prompts.txt --providers=openai --parallel=2
```

Output

Results are appended to `out.jsonl` (one JSON object per line): provider, prompt, response or error, and timing.

Notes and next steps
- Perplexity: the adapter in `scripts/send_prompts.js` is a stub. If you have an internal or public Perplexity API, implement the POST call in `sendPerplexity`.
- Respect rate limits and costs: start with small batches, low parallelism, and verify quotas.
- Consider adding retry/backoff and better error-handling for production runs.
