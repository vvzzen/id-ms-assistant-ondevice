"""Export the shared prompt and schema data the Swift app needs, from the Python source of truth.

    python eval/export_for_swift.py --tokenizer Qwen/Qwen3-1.7B   # same tokenizer and chat template as the adapter; or the MLX folder

Writes:
  swift-app/Sources/AssistantCore/Resources/system_prompt.txt
                           src.prompting.SYSTEM_PROMPT, byte for byte (bundled into the app)
  eval/expected_prompts_qwen3.jsonl
                           {"id", "prompt", "prompt_ids"} for every test row, rendered by the real Qwen3 chat template
                           (render_prompt, enable_thinking=False) and tokenized. The Swift MLX backend builds its prompt
                           by hand; `assistant-eval check-prompts` fails if any prompt or token id differs.
  swift-app/Sources/AssistantCore/Resources/schema.json              actions, slots and enum values from src.schema (the Swift @Generable types mirror it;
                           a Swift test compares the two)

Nothing here reads or changes labels; the test set is only used for its command texts.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UP = ROOT / "upstream"  # git submodule: vvzzen/id-ms-assistant-lora (schema, prompt, scorer, frozen test set)
sys.path.insert(0, str(UP))

from src.prompting import SYSTEM_PROMPT, render_prompt  # noqa: E402
from src.runtime import read_jsonl  # noqa: E402
from src.schema import ACTIONS, DATE_VALUES  # noqa: E402

RES = ROOT / "swift-app" / "Sources" / "AssistantCore" / "Resources"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--tokenizer", default="Qwen/Qwen3-1.7B")
    ap.add_argument("--data", default=str(UP / "data" / "test.jsonl"))
    args = ap.parse_args()

    from transformers import AutoTokenizer

    tok = AutoTokenizer.from_pretrained(args.tokenizer)
    RES.mkdir(parents=True, exist_ok=True)
    (RES / "system_prompt.txt").write_text(SYSTEM_PROMPT, encoding="utf-8")

    rows = read_jsonl(args.data)
    with open(ROOT / "eval" / "expected_prompts_qwen3.jsonl", "w", encoding="utf-8") as f:
        for r in rows:
            prompt = render_prompt(tok, r["text"])
            ids = tok(prompt, add_special_tokens=False)["input_ids"]
            f.write(json.dumps({"id": r["id"], "prompt": prompt, "prompt_ids": ids}, ensure_ascii=False) + "\n")

    schema = {
        "dates": DATE_VALUES,
        "actions": {
            name: {
                slot: {k: v for k, v in s.items() if k in ("kind", "required", "values")}
                for slot, s in spec["slots"].items()
            }
            for name, spec in ACTIONS.items()
        },
    }
    (RES / "schema.json").write_text(json.dumps(schema, indent=2) + "\n")
    print(f"wrote system_prompt.txt ({len(SYSTEM_PROMPT)} chars), schema.json -> {RES}; eval/expected_prompts_qwen3.jsonl ({len(rows)})")


if __name__ == "__main__":
    main()
