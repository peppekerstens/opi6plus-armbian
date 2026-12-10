# R6 - Thermal and power soak

- Date: 2026-11-29
- Status: partial 2026-12-10. 10+5 min soak on Qwen3-4B passed (stable tok/s, peak 64 C, no throttle). 30-60 min run open. See run report Test 5.
- Uncertainty: U8

## Question

Can the selected image/runtime sustain LLM load without thermal, power, or memory failure?

## Test steps

1. Run 30-60 minute inference loop.
2. Sample temperature, frequency, RSS, MemAvailable, throttling, dmesg errors.
3. Record ambient conditions, cooler, PSU, storage.
4. Note any OOM, crash, or performance collapse.

## Output

- `docs/runs/YYYY-MM-DD-soak.md`

## Exit criteria

- Pass: stable run, no OOM, acceptable thermal behavior.
- Fail: throttling collapse, OOM, shutdown, or repeated errors.
