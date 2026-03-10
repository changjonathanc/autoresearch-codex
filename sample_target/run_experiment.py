# /// script
# requires-python = ">=3.12"
# ///

from __future__ import annotations

import argparse
import json
import math
from pathlib import Path


def clamp(value: float, lo: float, hi: float) -> float:
    return max(lo, min(hi, value))


def score_candidate(cfg: dict[str, object]) -> tuple[float, int]:
    width = int(cfg["width"])
    depth = int(cfg["depth"])
    lr = float(cfg["learning_rate"])
    dropout = float(cfg["dropout"])
    residual_scale = float(cfg["residual_scale"])
    activation = str(cfg["activation"])
    use_adapter = bool(cfg["use_adapter"])
    adapter_rank = int(cfg["adapter_rank"])

    score = 3.40

    # Main basin.
    score += 0.0000022 * (width - 368) ** 2
    score += 0.0080 * (depth - 8) ** 2
    score += 0.0850 * (math.log10(lr) - math.log10(0.0018)) ** 2
    score += 4.2000 * (dropout - 0.065) ** 2
    score += 1.2000 * (residual_scale - 1.08) ** 2

    # Activation preference.
    if activation == "gelu":
        score += 0.0000
    elif activation == "silu":
        score += 0.0065
    elif activation == "relu2":
        score += 0.0140
    else:
        score += 0.0500

    # Adapter tradeoff: small benefit only in the right regime.
    if use_adapter:
        score -= 0.0100
        score += 0.0012 * (adapter_rank - 8) ** 2
        if width < 288:
            score += 0.0120
        if depth > 10:
            score += 0.0100
    else:
        score += 0.0020
        if adapter_rank != 0:
            score += 0.0250

    # Interaction terms and shallow local optima.
    if width > 416 and depth > 9:
        score += 0.0180
    if dropout < 0.035 and depth > 8:
        score += 0.0220
    if activation == "silu" and residual_scale > 1.10:
        score -= 0.0040
    if activation == "gelu" and 336 <= width <= 400 and 7 <= depth <= 9:
        score -= 0.0060
    if use_adapter and 6 <= depth <= 9 and 320 <= width <= 416:
        score -= 0.0040

    # Simplicity bias: tiny penalty for unnecessary complexity.
    complexity = 0.0
    complexity += max(0, depth - 8) * 0.0010
    complexity += max(0, width - 384) / 256.0 * 0.0015
    complexity += 0.0025 if use_adapter else 0.0
    score += complexity

    score = round(clamp(score, 3.20, 4.20), 6)

    memory_mib = 2200
    memory_mib += int(width * depth * 1.8)
    memory_mib += int(600 * max(0.0, residual_scale - 1.0))
    memory_mib += 380 if use_adapter else 0
    memory_mib += 28 * adapter_rank
    memory_mib = max(memory_mib, 1800)

    return score, memory_mib


def main() -> None:
    parser = argparse.ArgumentParser(description="Run a toy deterministic benchmark for the autoresearch scaffold.")
    parser.add_argument("--config", required=True, type=Path)
    args = parser.parse_args()

    cfg = json.loads(args.config.read_text())
    val_loss, memory_mib = score_candidate(cfg)

    print("candidate:", json.dumps(cfg, sort_keys=True))
    print(f"val_loss:{val_loss:.6f}")
    print(f"peak memory allocated:{memory_mib} MiB")


if __name__ == "__main__":
    main()
