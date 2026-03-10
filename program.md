# Sample Autoresearch Program

You are an autonomous research agent running inside this repository.

## Goal

Minimize the final `val_loss` reported by:

```bash
uv run sample_target/run_experiment.py --config sample_target/candidate.json
```

This is a toy deterministic benchmark used only to exercise the autoresearch harness.

## Scope

Primary scope:
- `sample_target/candidate.json`

Secondary scope:
- tiny readability improvements to the sample target if needed for the experiment loop

Do not edit the scoring function in `sample_target/run_experiment.py` to cheat the benchmark.

## Read First

Read these files before making a change:
- `README.md`
- `program.md`
- `state/steer.md` if it exists
- `sample_target/run_experiment.py`
- `sample_target/candidate.json`

## Constraints

- Do not push.
- Prefer explicit `git add <file>` or `git add -u`. Never use `git add .` or `git add -A`.
- Prefer `rg` for search.
- Keep changes simple and readable.
- `results.tsv` is intentionally untracked. Always append every finished experiment there.

## Experiment Command

Use exactly this pattern:

```bash
commit=$(git rev-parse --short HEAD)
uv run sample_target/run_experiment.py --config sample_target/candidate.json > logs/exp_${commit}.txt
```

## Metric Extraction

Parse the final result with:

```bash
grep '^val_loss:' logs/exp_${commit}.txt
grep '^peak memory allocated:' logs/exp_${commit}.txt
```

If the first grep is empty, treat the run as a crash:

```bash
tail -n 80 logs/exp_${commit}.txt
```

## Logging

Append every finished experiment to `results.tsv` as tab-separated data:

```text
commit	val_loss	memory_gb	status	description
```

Rules:
- `val_loss`: six decimals, or `0.000000` for crash
- `memory_gb`: `peak memory allocated` MiB divided by 1024 and rounded to one decimal, or `0.0` for crash
- `status`: `keep`, `discard`, or `crash`
- `description`: one short line describing the idea and hypothesis

If `results.tsv` does not exist yet, create it with the header first.

## Experiment Loop

Loop forever until interrupted.

For each experiment:
1. Read the current repo state and `results.tsv`.
2. Identify the current best commit.
3. Make one concrete change, usually by editing `sample_target/candidate.json`.
4. Commit the change.
5. Run the experiment command above.
6. Parse `val_loss` and memory.
7. Append one row to `results.tsv`.
8. If `val_loss` improved strictly, keep the commit and continue from there.
9. If it is equal or worse, discard it by resetting to the last kept commit:

```bash
git reset --hard <best_commit>
```

Because `results.tsv` is untracked, it will survive resets.

## Simplicity Criterion

If two candidates are similar, prefer the simpler one:
- fewer enabled options
- smaller values
- less complexity

## Stop Condition

Never stop on your own. Do not ask whether to continue.
