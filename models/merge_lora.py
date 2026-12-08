"""Merge the Qwen3 LoRA adapter into the base weights (PEFT merge_and_unload) and optionally push.

Run on Colab (or any machine with ~16 GB RAM), NOT on the 8 GB Mac:

    python models/merge_lora.py \
        --adapter vvzzen/qwen3-1.7b-id-ms-assistant-lora \
        --out merged/qwen3-1.7b-id-ms-assistant \
        --push vvzzen/qwen3-1.7b-id-ms-assistant-merged

The merge is done in float32 and the result is saved in bfloat16 (the dtype the adapter was trained in),
so merging adds no extra rounding beyond the final bf16 cast. The merged model is what
`mlx_lm.convert` quantizes to 4-bit on the Mac (models/convert_mlx.sh).
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

CARD = """---
base_model: {base}
license: apache-2.0
language: [id, ms, en]
pipeline_tag: text-generation
tags: [merged-lora, function-calling, slot-filling, indonesian, malay, code-switching]
---

# {name}

`{base}` with the LoRA adapter [`{adapter}`](https://huggingface.co/{adapter}) merged in
(PEFT `merge_and_unload`, merged in float32, saved in bfloat16). Same model, no adapter needed at load time.

It maps colloquial Indonesian, Malay and Indonesian-English code-switched commands to one of 8 assistant
actions as flat JSON. Prompt it zero-shot with the system prompt from
[`src/prompting.py`](https://github.com/vvzzen/id-ms-assistant-lora/blob/main/src/prompting.py),
chat template with `enable_thinking=False`, greedy decoding.

Results, limitations and the on-device comparison: <https://github.com/vvzzen/id-ms-assistant-lora>.
"""


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--base", default="Qwen/Qwen3-1.7B")
    ap.add_argument("--adapter", default="vvzzen/qwen3-1.7b-id-ms-assistant-lora")
    ap.add_argument("--out", default="merged/qwen3-1.7b-id-ms-assistant")
    ap.add_argument("--push", default=None, help="Hub repo id to upload the merged model to")
    ap.add_argument("--private", action="store_true")
    ap.add_argument("--push-only", action="store_true", help="skip the merge; upload an already merged --out folder")
    args = ap.parse_args()
    out = Path(args.out)
    if not args.push_only:
        merge(args, out)
    if args.push:
        push(args, out)


def merge(args, out: Path) -> None:

    import torch
    from peft import PeftModel
    from transformers import AutoModelForCausalLM, AutoTokenizer

    print(f"loading {args.base} (float32, CPU) + adapter {args.adapter}")
    model = AutoModelForCausalLM.from_pretrained(args.base, dtype=torch.float32)
    model = PeftModel.from_pretrained(model, args.adapter)
    model = model.merge_and_unload()
    model = model.to(torch.bfloat16)

    # The adapter repo carries the tokenizer + chat template used in training.
    tok = AutoTokenizer.from_pretrained(args.adapter)

    out.mkdir(parents=True, exist_ok=True)
    model.save_pretrained(out, safe_serialization=True)
    tok.save_pretrained(out)
    (out / "merge_meta.json").write_text(
        json.dumps({"base": args.base, "adapter": args.adapter, "merge_dtype": "float32", "save_dtype": "bfloat16"}, indent=2)
    )
    print(f"saved merged model -> {out}")


def push(args, out: Path) -> None:
    from huggingface_hub import HfApi

    (out / "README.md").write_text(CARD.format(base=args.base, adapter=args.adapter, name=args.push.split("/")[-1]))
    api = HfApi()
    api.create_repo(args.push, private=args.private, exist_ok=True)
    api.upload_folder(folder_path=str(out), repo_id=args.push)
    print(f"https://huggingface.co/{args.push}")


if __name__ == "__main__":
    main()
