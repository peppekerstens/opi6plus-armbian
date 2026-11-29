# Benchmark set

This folder holds the small prompt set for pre-hardware script validation and first hardware runs.

## Files

- `prompts.jsonl` - prompt set. Each line has `id`, `prompt`, and optional `max_tokens`.

## Rules

- Keep the set small and stable across vendor and Armbian runs.
- Do not include secrets or personal data.
- Record model name, quantization, runtime flags, and image/kernel in the run report.
- Add new prompts only when the change is recorded in the run report.
