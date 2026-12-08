"""Run the frozen test set through the MLX 4-bit model on Apple silicon (Python, mlx-lm).

    python eval/run_mlx_eval.py \
        --model models/mlx/qwen3-1.7b-id-ms-assistant-4bit \
        --out results/runs/mlx4bit_python.jsonl

Same system prompt and chat template as scripts/predict.py (src.prompting.render_prompt, thinking off),
greedy decoding, max 128 new tokens, one example at a time (batch size 1, like an app would run it).
Each output row is a test row plus `output` (so scripts/evaluate.py can score it) and timing fields.
"""

from __future__ import annotations

import argparse
import platform
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UP = ROOT / "upstream"  # git submodule: vvzzen/id-ms-assistant-lora (schema, prompt, scorer, frozen test set)
sys.path.insert(0, str(UP))

from src.prompting import render_prompt  # noqa: E402
from src.runtime import read_jsonl, write_jsonl  # noqa: E402


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", default=str(ROOT / "models" / "mlx" / "qwen3-1.7b-id-ms-assistant-4bit"),
                    help="local MLX folder or Hub id")
    ap.add_argument("--data", default=str(UP / "data" / "test.jsonl"))
    ap.add_argument("--out", default=str(ROOT / "results" / "runs" / "mlx4bit_python.jsonl"))
    ap.add_argument("--max-new-tokens", type=int, default=128)
    ap.add_argument("--limit", type=int, default=None, help="first N rows only (smoke test)")
    ap.add_argument("--dump-prompts", default=None,
                    help="also write the exact rendered prompts (jsonl: id, prompt) for the Swift parity check")
    args = ap.parse_args()

    from mlx_lm import load, stream_generate
    from mlx_lm.sample_utils import make_sampler

    model, tokenizer = load(args.model)
    sampler = make_sampler(temp=0.0)  # greedy (argmax)

    rows = read_jsonl(args.data)
    if args.limit:
        rows = rows[: args.limit]
    prompts = [render_prompt(tokenizer, r["text"]) for r in rows]
    print("---- first prompt ----\n" + prompts[0] + "\n----------------------")
    if args.dump_prompts:
        write_jsonl(args.dump_prompts, [{"id": r["id"], "prompt": p} for r, p in zip(rows, prompts)])

    # One untimed warm-up so the first row doesn't pay for Metal kernel compilation.
    for _ in stream_generate(model, tokenizer, prompts[0], max_tokens=4, sampler=sampler):
        pass

    preds = []
    for i, (row, prompt) in enumerate(zip(rows, prompts)):
        ids = tokenizer.encode(prompt, add_special_tokens=False)
        text, last = "", None
        t0 = time.perf_counter()
        for resp in stream_generate(model, tokenizer, ids, max_tokens=args.max_new_tokens, sampler=sampler):
            text += resp.text
            last = resp
        latency = time.perf_counter() - t0
        preds.append({
            **row,
            "output": text.strip(),
            "backend": "mlx_python_4bit",
            "latency_ms": round(latency * 1000, 1),
            "prompt_tokens": last.prompt_tokens if last else None,
            "output_tokens": last.generation_tokens if last else None,
            "tokens_per_sec": round(last.generation_tps, 1) if last else None,
            "peak_memory_gb": round(last.peak_memory, 2) if last else None,
            "rejected": False,
        })
        if i < 3 or (i + 1) % 25 == 0:
            print(f"  {i + 1}/{len(rows)}  {latency * 1000:.0f} ms  {row['text']!r} -> {text.strip()!r}")

    write_jsonl(args.out, preds)
    print(f"wrote {len(preds)} predictions -> {args.out}  ({platform.machine()}, {platform.mac_ver()[0]})")


if __name__ == "__main__":
    main()
