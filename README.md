# autoresearch-codex

Generic scaffold for running a long-lived Codex autoresearch loop inside a Git repository.

This repo is meant to be copied and adapted. It shows a practical pattern for:
- running `codex exec` in a loop
- resuming the same Codex thread with `codex exec resume --last`
- steering the agent without changing tracked files
- logging experiment results while still using `git reset --hard`
- supervising the loop with `tmux`

It also includes a tiny deterministic sample target so you can test the loop without GPUs, remote machines, or a real training job.

## What You Get

- [`program.md`](program.md): the repo-local control document Codex reads each turn
- [`scripts/run_codex_loop.sh`](scripts/run_codex_loop.sh): the core loop runner
- [`scripts/start_tmux_loop.sh`](scripts/start_tmux_loop.sh): start the loop in `tmux`
- [`scripts/stop_tmux_loop.sh`](scripts/stop_tmux_loop.sh): stop the loop
- [`scripts/status.sh`](scripts/status.sh): inspect current status quickly
- [`state/steer.md.example`](state/steer.md.example): template for untracked steering
- [`sample_target/run_experiment.py`](sample_target/run_experiment.py): a tiny benchmark Codex can optimize
- [`sample_target/candidate.json`](sample_target/candidate.json): the editable sample configuration

## Prerequisites

- `codex` installed and authenticated
- `tmux`
- `git`
- `uv`

You can confirm the main dependency with:

```bash
codex --version
```

## Why This Pattern Works

The scaffold separates long-lived instructions from live operator steering:

- tracked `program.md`: durable experiment protocol
- untracked `state/steer.md`: current tactical guidance
- untracked `results.tsv`: experiment ledger that survives hard resets

That separation matters because the autoresearch loop typically discards losing experiments with:

```bash
git reset --hard <best_commit>
```

If steering or results are tracked, resets will erase them.

## Quick Start

Clone or copy the repo, then:

```bash
cd ~/github/autoresearch-codex
cp state/steer.md.example state/steer.md
```

Start the loop in `tmux`:

```bash
./scripts/start_tmux_loop.sh
```

Inspect progress:

```bash
./scripts/status.sh
tmux attach -t autoresearch-codex
```

Stop the loop:

```bash
./scripts/stop_tmux_loop.sh
```

## Sample Target

The sample benchmark is intentionally tiny and deterministic.

Run it directly:

```bash
uv run sample_target/run_experiment.py --config sample_target/candidate.json
```

Example output:

```text
candidate: {"activation": "gelu", "adapter_rank": 0, "depth": 6, ...}
val_loss:3.452906
peak memory allocated:5656 MiB
```

The loop uses those two lines as metrics.

## How the Loop Works

[`scripts/run_codex_loop.sh`](scripts/run_codex_loop.sh) does this forever:

1. On the first turn:
   - run `codex exec`
   - ask Codex to read `README.md`, `program.md`, and optionally `state/steer.md`
2. On later turns:
   - run `codex exec resume --last`
   - continue from the same Codex session
3. If resume fails:
   - remove the bootstrap marker
   - fall back to a fresh initial turn on the next loop cycle

The loop also:
- writes Codex logs into `logs/`
- writes the latest final response into `state/last_message.txt`
- creates `results.tsv` automatically if it does not exist
- uses an isolated `CODEX_HOME` per repo so the session can resume cleanly

## Steering

Create `state/steer.md` from the example:

```bash
cp state/steer.md.example state/steer.md
```

Typical contents:

```md
Current best commit is `abc1234`.

Steer:
- Prefer simple changes over complex rewrites.
- Treat gains smaller than 0.0010 as provisional.
- Focus on config changes before changing benchmark code.
```

That file is read every turn and is intentionally untracked.

## Adapting This Repo To Your Own Project

Replace the sample target with your real experiment loop:

1. Rewrite [`program.md`](program.md) for your project.
2. Replace the experiment command in `program.md`.
3. Replace the metric parsing rules in `program.md`.
4. Adjust the allowed edit scope in `program.md`.
5. Keep `results.tsv` and `state/steer.md` untracked.

You usually do not need to change the shell loop script.

## Suggested Workflow

Use the sample target first to validate the harness:

1. Start the loop.
2. Watch Codex edit `sample_target/candidate.json`.
3. Confirm that `results.tsv` grows.
4. Confirm that losing commits get reset away.
5. Confirm that editing `state/steer.md` changes the next turns.

Once that works, port the scaffold into your real repo.

## Notes

- This scaffold assumes you are comfortable giving Codex low-friction or fully automatic execution in a repository you control.
- The sample target is intentionally deterministic so it is easy to see whether the loop is behaving correctly.
- For real research loops, you may want a “confirm small wins” policy in `program.md`.

## License

MIT. See [`LICENSE`](LICENSE).
