"""Build the on-device comparison tables (backend x language style) from run files.

    python eval/report.py \
        qwen3_lora_bf16=upstream/results/finetuned.jsonl \
        mlx4bit_python=results/runs/mlx4bit_python.jsonl \
        mlx_swift_4bit=results/runs/mlx_swift_4bit.jsonl \
        apple_fm_guided=results/runs/apple_fm_guided.jsonl \
        apple_fm_text=results/runs/apple_fm_text.jsonl

Scoring is src/metrics.evaluate, the same code as every earlier run. A rejected or failed row has an empty
output, so it counts as invalid output and wrong action (the honest user-facing number); the tables also
show accuracy on answered rows only, so rejection and accuracy can be told apart.

Writes results/results.md (tables + quantization cost) and results/runs/metrics_<name>.json.
Runs that don't exist yet are skipped with a note.
"""

from __future__ import annotations

import argparse
import json
import statistics
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UP = ROOT / "upstream"  # git submodule: vvzzen/id-ms-assistant-lora (schema, prompt, scorer, frozen test set)
sys.path.insert(0, str(UP))

from src.metrics import evaluate  # noqa: E402
from src.runtime import read_jsonl  # noqa: E402
from src.schema import STYLES  # noqa: E402

STYLE_NAMES = {"formal_id": "Formal ID", "jakarta_slang": "Jakarta slang", "malay": "Malay", "code_switch": "Code-switch"}
DESCRIPTIONS = {
    "qwen3_lora_bf16": "Qwen3-1.7B + LoRA, bf16, transformers on a Colab L4 (reference)",
    "qwen3_merged_bf16": "Qwen3-1.7B, LoRA merged, bf16, transformers on Colab",
    "mlx4bit_python": "Qwen3-1.7B + LoRA, merged, MLX 4-bit, mlx-lm (Python) on the Mac",
    "mlx_swift_4bit": "Qwen3-1.7B + LoRA, merged, MLX 4-bit, mlx-swift-lm in the app's CLI",
    "apple_fm_guided": "Apple Foundation Model, guided generation (@Generable)",
    "apple_fm_text": "Apple Foundation Model, plain text, same parser as Qwen3",
}


def pct(x) -> str:
    return "–" if x is None else f"{100 * x:.0f}%"


def num(x, fmt="{:.0f}") -> str:
    return "–" if x is None else fmt.format(x)


def table(header, rows) -> str:
    out = ["| " + " | ".join(header) + " |", "|" + "|".join("---" for _ in header) + "|"]
    return "\n".join(out + ["| " + " | ".join(r) + " |" for r in rows])


def summarize(rows: list[dict]) -> dict:
    """Metrics for a subset of rows: accuracy (all rows), rejection, answered-only accuracy, speed."""
    if not rows:
        return {}
    r = evaluate(rows)["overall"]
    rejected = [x for x in rows if x.get("rejected")]
    errored = [x for x in rows if not x.get("rejected") and x.get("error")]
    answered = [x for x in rows if not x.get("rejected") and not x.get("error")]
    ans = evaluate(answered)["overall"] if answered else {}
    lat = [x["latency_ms"] for x in rows if x.get("latency_ms") is not None and not x.get("rejected")]
    tps = [x["tokens_per_sec"] for x in rows if x.get("tokens_per_sec")]
    return {
        "n": len(rows),
        "rejection_rate": len(rejected) / len(rows),
        "error_rate": len(errored) / len(rows),
        "valid_output": r["valid_json"],
        "action_acc": r["intent_acc"],
        "slot_acc": r["slot_recall"],
        "exact_match": r["exact_match"],
        "answered_exact_match": ans.get("exact_match"),
        "mean_latency_ms": statistics.mean(lat) if lat else None,
        "median_latency_ms": statistics.median(lat) if lat else None,
        "mean_tokens_per_sec": statistics.mean(tps) if tps else None,
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("runs", nargs="+", help="name=path/to/predictions.jsonl")
    ap.add_argument("--out", default=str(ROOT / "results" / "results.md"))
    args = ap.parse_args()

    runs, missing = {}, []
    for spec in args.runs:
        name, path = spec.split("=", 1)
        if Path(path).exists():
            runs[name] = read_jsonl(path)
        else:
            missing.append(f"`{name}` ({path})")
    if not runs:
        sys.exit("no run files found")

    metrics = {}
    for name, rows in runs.items():
        metrics[name] = {"overall": summarize(rows),
                         "by_style": {s: summarize([x for x in rows if x["style"] == s]) for s in STYLES}}
        out = ROOT / "results" / "runs" / f"metrics_{name}.json"
        out.parent.mkdir(parents=True, exist_ok=True)
        out.write_text(json.dumps(metrics[name], indent=2))

    md = ["# On-device comparison: Apple Foundation Model vs fine-tuned Qwen3-1.7B", "",
          f"Frozen test set `upstream/data/test.jsonl`: {next(iter(runs.values())).__len__()} examples, 25 per style. "
          "One example = 1 point overall, 4 points within a style. Scored by `src/metrics.py`.", ""]
    md += ["Runs:", ""] + [f"- `{n}`: {DESCRIPTIONS.get(n, '')}" for n in runs] + [""]
    if missing:
        md += ["Not run yet: " + ", ".join(missing), ""]

    cols = ["Rejected", "Valid output", "Action acc.", "Slot acc.", "Exact match", "EM (answered only)",
            "Mean latency", "Median latency", "Tokens/s"]

    def row_cells(m):
        return [pct(m.get("rejection_rate")), pct(m.get("valid_output")), pct(m.get("action_acc")),
                pct(m.get("slot_acc")), pct(m.get("exact_match")), pct(m.get("answered_exact_match")),
                num(m.get("mean_latency_ms"), "{:.0f} ms"), num(m.get("median_latency_ms"), "{:.0f} ms"),
                num(m.get("mean_tokens_per_sec"), "{:.1f}")]

    md += ["## Overall", "", table(["Backend"] + cols, [[n] + row_cells(m["overall"]) for n, m in metrics.items()]), ""]
    md += ["## By backend x language style", ""]
    md.append(table(["Backend", "Style"] + cols,
                    [[n, STYLE_NAMES[s]] + row_cells(m["by_style"][s]) for n, m in metrics.items() for s in STYLES]))
    md += ["", "## Exact match by language style", ""]
    md.append(table(["Backend"] + [STYLE_NAMES[s] for s in STYLES],
                    [[n] + [pct(m["by_style"][s].get("exact_match")) for s in STYLES] for n, m in metrics.items()]))

    # Quantization cost: reference bf16 vs each 4-bit run, example by example.
    ref = "qwen3_lora_bf16"
    if ref in runs:
        md += ["", "## Quantization cost (bf16 → MLX 4-bit)", ""]
        ref_scored = {e["id"]: e for e in evaluate(runs[ref])["examples"]}
        for name in [n for n in runs if n.startswith("mlx")]:
            scored = {e["id"]: e for e in evaluate(runs[name])["examples"]}
            lost = [i for i in ref_scored if ref_scored[i]["exact_match"] and not scored[i]["exact_match"]]
            gained = [i for i in ref_scored if not ref_scored[i]["exact_match"] and scored[i]["exact_match"]]
            same = sum(ref_scored[i]["output"].strip() == scored[i]["output"].strip() for i in ref_scored)
            d = metrics[name]["overall"]["exact_match"] - metrics[ref]["overall"]["exact_match"]
            md += [f"**{name}**: exact match {pct(metrics[ref]['overall']['exact_match'])} → "
                   f"{pct(metrics[name]['overall']['exact_match'])} ({100 * d:+.0f} points); "
                   f"identical output on {same}/{len(ref_scored)} examples; "
                   f"{len(lost)} newly wrong, {len(gained)} newly right.", ""]
            for i in lost + gained:
                tag = "newly wrong" if i in lost else "newly right"
                md.append(f"- {tag} `{i}` {scored[i]['text']!r}: bf16 `{ref_scored[i]['output']}` → 4-bit `{scored[i]['output']}`")
            md.append("")

    # Rejections, listed in full.
    for name, rows in runs.items():
        rej = [x for x in rows if x.get("rejected")]
        if rej:
            md += [f"## Rejections: {name} ({len(rej)}/{len(rows)})", ""]
            by_reason = {}
            for x in rej:
                by_reason.setdefault(x.get("rejection_reason"), []).append(x)
            for reason, xs in by_reason.items():
                styles = ", ".join(f"{STYLE_NAMES[s]} {sum(x['style'] == s for x in xs)}" for s in STYLES)
                md.append(f"- `{reason}`: {len(xs)} ({styles})")
            md += [""]

    md += ["Rejected = the framework declined to answer (unsupported language/locale, guardrail, refusal); "
           "those rows count as invalid output in every other column except *EM (answered only)*. "
           "Latency is wall-clock per command, batch size 1, after one untimed warm-up; rejected rows are "
           "left out of latency. Apple's tokens/s is output tokens over the whole call (it doesn't report "
           "prefill and decode time separately); MLX tokens/s is decode only, so the two aren't directly comparable."]
    Path(args.out).write_text("\n".join(md) + "\n")
    print("\n".join(md))


if __name__ == "__main__":
    main()
