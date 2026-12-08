# On-device Indonesian/Malay assistant: Apple Foundation Models vs a fine-tuned Qwen3

How well do on-device models serve Indonesian and Malay speakers today? This project runs the same frozen
100-example test set, with the same 8 assistant actions and slots, through two models that both run locally on a
MacBook Air M1 (8 GB), and a SwiftUI app that shows them side by side.

It builds on [vvzzen/id-ms-assistant-lora](https://github.com/vvzzen/id-ms-assistant-lora), a LoRA fine-tune of
Qwen3-1.7B that maps formal Indonesian, Jakarta slang, Malaysian Malay and Indonesian-English code-switched
commands to JSON tool calls (91% exact match vs 62% for an 8-shot baseline). That repo is included as a git
submodule in `upstream/`, pinned to a fixed commit, and provides the schema (`src/schema.py`), the prompt
(`src/prompting.py`), the scorer (`src/metrics.py`) and the frozen test set (`data/test.jsonl`). Nothing in it is
changed here.

> **Status: work in progress.** The code is written; the merge, the 4-bit conversion and the runs have not
> happened yet, so there are no results yet.

## The two backends

- **Apple's on-device Foundation Model** (`SystemLanguageModel.default`, the FoundationModels framework).
  Indonesian and Malay are not among its officially supported languages, and Apple Intelligence on the Mac
  needs the device and Siri language set to English. When the framework declines a command (unsupported language,
  guardrail, refusal), that is recorded as a **rejection**, not worked around: no translation, no locale tricks.
- **The fine-tuned Qwen3-1.7B**: LoRA merged into the base weights, converted to MLX 4-bit, run through
  `mlx-swift-lm`.

This is a gap analysis, not a takedown. Apple's model is a general model built for the languages Apple supports,
while the Qwen3 adapter was trained on this exact task and these four styles. The question is how far a
general on-device model is from serving these users, and what a small task-specific adapter closes.

Results will go in `results/results.md`: backend × style (formal Indonesian, Jakarta slang, Malay, code-switch) with
rejection rate, valid output, action accuracy, slot accuracy, exact match, latency, tokens/s, and the quantization
cost of going from bf16 to 4-bit.

## Method

- **Same input, same scorer.** Both backends get `SYSTEM_PROMPT` from `upstream/src/prompting.py`, exported byte
  for byte to the app by `eval/export_for_swift.py`. Both write jsonl rows in the format the original
  `scripts/predict.py` writes, scored by the unchanged `upstream/src/metrics.py`. Greedy decoding, batch size 1, one
  untimed warm-up, a fresh session per command.
- **Apple backend, two modes.** `apple_fm_guided` uses guided generation into a `@Generable` enum that mirrors the
  8 actions (a unit test checks it against the schema), with `anyOf` guides for dates and enums. Times are guided by description only: on macOS 27 the
  on-device model throws `unsupportedGenerationGuide` for a regex guide, so an `HH:MM` regex guide made every
  request fail. This is how Apple intends the API to be used, and it makes the action and enum values
  schema-valid by construction. `apple_fm_text` asks for plain text and parses it like Qwen3's output, for a like-for-like comparison.
- **Qwen3 prompt parity.** The Swift app writes the Qwen3 chat template out by hand.
  `assistant-eval check-prompts` checks every test prompt against the real Jinja template from transformers
  (`eval/expected_prompts_qwen3.jsonl`), both the string and the token ids.
- **Quantization cost** is measured twice: mlx-lm in Python, and mlx-swift-lm in the app, each against the bf16 run.

## Reproduce

```bash
git clone --recurse-submodules https://github.com/vvzzen/id-ms-assistant-ondevice.git
cd id-ms-assistant-ondevice
```

1. **Merge on Colab** (free T4 or CPU): open [`models/merge_lora_colab.ipynb`](models/merge_lora_colab.ipynb) and
   run all. It merges the adapter with PEFT `merge_and_unload` (float32 merge, bf16 save), checks that the merged
   model still scores like the adapter, and pushes `vvzzen/qwen3-1.7b-id-ms-assistant-merged`.
2. **Convert on the Mac** (Apple silicon):
   ```bash
   python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
   bash models/convert_mlx.sh --upload --clean-cache   # -> models/mlx/qwen3-1.7b-id-ms-assistant-4bit
   .venv/bin/python eval/run_mlx_eval.py               # -> results/runs/mlx4bit_python.jsonl
   ```
3. **App and batch eval** (macOS 27, Xcode 27). MLX compiles Metal shaders, so Xcode's Metal toolchain must be
   installed once: `xcodebuild -downloadComponent MetalToolchain`.
   ```bash
   cd swift-app
   xcodebuild -scheme assistant-eval -destination 'platform=macOS' -derivedDataPath .build/xcode build
   E=.build/xcode/Build/Products/Debug/assistant-eval
   $E availability && $E check-prompts
   $E run --backend mlx && $E run --backend apple && $E run --backend apple-text
   cd .. && .venv/bin/python eval/report.py qwen3_lora_bf16=upstream/results/finetuned.jsonl \
       mlx4bit_python=results/runs/mlx4bit_python.jsonl mlx_swift_4bit=results/runs/mlx_swift_4bit.jsonl \
       apple_fm_guided=results/runs/apple_fm_guided.jsonl apple_fm_text=results/runs/apple_fm_text.jsonl
   ```
   The app: open `swift-app/Package.swift` in Xcode and run the `AssistantApp` scheme. Type a command, pick a
   backend (or both side by side) and you get an action card (e.g. "⏰ Alarm · 06:00 · tomorrow"), the raw JSON,
   latency and tokens/s. [`swift-app/DEMO_SCRIPT.md`](swift-app/DEMO_SCRIPT.md) is a 30-second screen-recording script.

## Layout

```
upstream/        git submodule: vvzzen/id-ms-assistant-lora (schema, prompt, scorer, frozen test set), unchanged
models/          Colab merge notebook (merge_lora.py, make_merge_notebook.py), MLX 4-bit conversion (convert_mlx.sh)
eval/            MLX Python eval, prompt/schema export for Swift, report (results table)
swift-app/       SwiftUI app + assistant-eval CLI (Apple Foundation Models and MLX backends)
results/         results.md and per-run files in results/runs/ (after the runs)
```

## Limitations

- **Small, synthetic test set.** 100 examples (25 per style), drafted by an LLM (Claude, by Anthropic) and reviewed
  by hand, written in the same process as Qwen3's training data. Qwen3 is tested in-distribution; Apple's model
  has never seen the labeling rules except through the system prompt. Small differences are noise (1 example = 4
  points per style).
- **The labeling rules favour the fine-tuned model.** Conventions like "*ntar* alone sets no date" or dropping
  possessives from names are learnable from the training data but only described to Apple's model. Some of
  Apple's "errors" are reasonable readings that differ from the convention.
- **Unsupported language.** Indonesian and Malay are not officially supported by Apple's on-device model, so its
  rejections and accuracy describe a configuration Apple doesn't promise to handle. That is the gap this measures.
- **One machine.** Latency and tokens/s come from a single MacBook Air M1 with 8 GB, with other apps closed.
  The two backends report tokens/s differently.

The eval scripts, merge notebook and Swift app were written with help from an LLM coding assistant
(Claude, by Anthropic) and reviewed by me.
