This sample target is deliberately small and deterministic.

Codex is expected to optimize:
- [`candidate.json`](candidate.json)

The benchmark is run with:

```bash
uv run sample_target/run_experiment.py --config sample_target/candidate.json
```

The script prints:
- `val_loss:<score>`
- `peak memory allocated:<mem> MiB`

The objective function contains:
- a main basin
- a few local optima
- a mild complexity penalty

That is enough to exercise an autoresearch loop without needing a real training job.
