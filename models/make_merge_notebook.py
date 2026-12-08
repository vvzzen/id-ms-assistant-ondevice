"""Generate models/merge_lora_colab.ipynb from models/merge_lora.py (keeps the notebook diff-able as Python).

    python models/make_merge_notebook.py

"""

import json
from pathlib import Path

HERE = Path(__file__).resolve().parent

CELLS = [
    ("md", """# Merge the Qwen3 LoRA adapter and push the merged model

Step 1 of the on-device comparison (see `README.md`). The 8 GB Mac can't merge a 1.7B model comfortably, so
this runs on Colab. **Runtime → Change runtime type → T4 GPU** (CPU-only also works; the merge runs on CPU in
float32 and needs ~8 GB RAM).

1. Merge `vvzzen/qwen3-1.7b-id-ms-assistant-lora` into `Qwen/Qwen3-1.7B` (float32 merge, bf16 save).
2. Sanity check: the merged bf16 model must score like the adapter run (91% exact match) on the frozen test set,
   using the original repo's unchanged `scripts/predict.py` and `scripts/evaluate.py` (the `upstream/` submodule).
3. Push to `vvzzen/qwen3-1.7b-id-ms-assistant-merged`; the Mac then converts it to MLX 4-bit."""),
    ("code", "!nvidia-smi --query-gpu=name,memory.total --format=csv || echo 'no GPU (fine for the merge)'"),
    ("code", """REPO_URL = "https://github.com/vvzzen/id-ms-assistant-ondevice.git"
ADAPTER = "vvzzen/qwen3-1.7b-id-ms-assistant-lora"
MERGED_REPO = "vvzzen/qwen3-1.7b-id-ms-assistant-merged"

import os
if not os.path.exists("/content/project"):
    !git clone -q --recurse-submodules {REPO_URL} /content/project
%cd /content/project/upstream
!pip install -q -r requirements.txt
!python scripts/build_data.py --check"""),
    ("md", "## 1. Merge"),
    ("code", "!python ../models/merge_lora.py --adapter {ADAPTER} --out ../merged/qwen3-1.7b-id-ms-assistant"),
    ("md", """## 2. Sanity check the merged model (bf16, greedy, same prompt)
Should match `upstream/results/metrics_qwen3_lora.json` (91% exact match) within a point or two: the merge itself
should cost nothing. Written to this repo's `results/runs/`, so the original repo's results are not touched."""),
    ("code", """!python scripts/predict.py --model ../merged/qwen3-1.7b-id-ms-assistant --out ../results/runs/qwen3_merged_bf16.jsonl
!python scripts/evaluate.py --out-dir ../results/runs/_merged_check qwen3_merged_bf16=../results/runs/qwen3_merged_bf16.jsonl"""),
    ("md", "## 3. Push the merged model\nLog in with a token that has write access (paste it into the widget; don't put it in the notebook)."),
    ("code", """from huggingface_hub import notebook_login
notebook_login()"""),
    ("code", "!python ../models/merge_lora.py --push-only --adapter {ADAPTER} --out ../merged/qwen3-1.7b-id-ms-assistant --push {MERGED_REPO}"),
    ("md", "## 4. Keep the sanity-check predictions\nDownload and copy into `results/runs/` in the repo on the Mac."),
    ("code", """!cd .. && zip -qr merged_check.zip results/runs
from google.colab import files
files.download("../merged_check.zip")"""),
]


def cell(kind, src):
    lines = src.splitlines(keepends=True)
    if kind == "md":
        return {"cell_type": "markdown", "metadata": {}, "source": lines}
    return {"cell_type": "code", "metadata": {}, "execution_count": None, "outputs": [], "source": lines}


nb = {
    "nbformat": 4,
    "nbformat_minor": 5,
    "metadata": {
        "accelerator": "GPU",
        "colab": {"provenance": [], "gpuType": "L4"},
        "kernelspec": {"display_name": "Python 3", "name": "python3"},
        "language_info": {"name": "python"},
    },
    "cells": [cell(k, s) for k, s in CELLS],
}
(HERE / "merge_lora_colab.ipynb").write_text(json.dumps(nb, indent=1, ensure_ascii=False) + "\n")
print("wrote", HERE / "merge_lora_colab.ipynb")
