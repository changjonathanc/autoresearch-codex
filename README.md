# autoresearch-codex

Minimal scaffold for running a long-lived Codex autoresearch loop inside a Git repo.

This repo includes:
- a generic `program.md` that tells Codex how to run an experiment loop
- a durable steering mechanism via untracked `state/steer.md`
- a `codex exec` loop runner with `resume --last`
- a tiny deterministic sample target in `sample_target/`

The sample target is intentionally small. It gives you a safe place to verify that:
- the loop can edit code or config
- experiments are logged to `results.tsv`
- losing changes are discarded with `git reset --hard`
- steering survives resets because it lives in an untracked file

## Quick Start

1. Initialize the repo once:

```bash
cd ~/github/autoresearch-codex
git init -b main
cp state/steer.md.example state/steer.md
```

2. Start the loop in `tmux`:

```bash
tmux new-session -d -s autoresearch-codex \
  "bash -lc 'cd ~/github/autoresearch-codex && ./scripts/run_codex_loop.sh .'"
```

3. Inspect progress:

```bash
tmux attach -t autoresearch-codex
tail -f logs/$(ls -t logs | head -n 1)
cat results.tsv
```

## How It Works

- `program.md` defines the research objective and experiment protocol.
- `scripts/run_codex_loop.sh` runs:
  - `codex exec` on the first turn
  - `codex exec resume --last` on later turns
- `state/steer.md` is read every turn and is not tracked by git.
- `results.tsv` is also untracked so it survives `git reset --hard`.

## Sample Target

The toy benchmark lives in:
- [sample_target/run_experiment.py](sample_target/run_experiment.py)
- [sample_target/candidate.json](sample_target/candidate.json)

The experiment prints:
- `val_loss:<score>`
- `peak memory allocated:<mem> MiB`

That matches the parsing style used by the loop in `program.md`.

## Files

- [program.md](program.md)
- [scripts/run_codex_loop.sh](scripts/run_codex_loop.sh)
- [state/steer.md.example](state/steer.md.example)
- [sample_target/run_experiment.py](sample_target/run_experiment.py)
- [sample_target/candidate.json](sample_target/candidate.json)
