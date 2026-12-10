# Error analysis: on-device runs

Frozen test set: 100 commands, 25 per style. One example is 1 point overall and 4 points within a style, so
differences of a few points are noise. Full tables are in [`results.md`](results.md). The per-run failure lists
(every failing example, made with the original repo's `scripts/error_analysis.py`) are in
[`runs/error_analysis_mlx_swift_4bit.md`](runs/error_analysis_mlx_swift_4bit.md),
[`runs/error_analysis_apple_fm_guided.md`](runs/error_analysis_apple_fm_guided.md) and
[`runs/error_analysis_apple_fm_text.md`](runs/error_analysis_apple_fm_text.md).

| Backend | Exact match | Formal ID | Jakarta slang | Malay | Code-switch |
|---|---|---|---|---|---|
| Qwen3 + LoRA, bf16 | 91% | 92% | 88% | 92% | 92% |
| Qwen3 + LoRA, MLX 4-bit (Swift) | 75% | 72% | 60% | 88% | 80% |
| Apple Foundation Model, guided | 54% | 60% | 44% | 56% | 56% |
| Apple Foundation Model, plain text | 63% | 64% | 60% | 68% | 60% |

## 1. Quantization: bf16 → 4-bit costs 16 points

The merged bf16 model matches the adapter exactly (91%, same outputs), so merging cost nothing. The 4-bit model
drops to 74% (mlx-lm, Python) and 75% (mlx-swift-lm, Swift). The two 4-bit runs agree with each other, so the drop
comes from the quantization and not from the Swift port. Against bf16, 18 examples regressed and 2 improved.

- **Broken JSON (11 examples).** The most common new failure: quotes dropped around values or keys, e.g.
  `{"intent": get_weather, date: tomorrow}`. The action and slot values are usually right; the format isn't.
  Formal Indonesian is hit hardest (5 of 25).
- **Time arithmetic (6).** Colloquial times lose their AM/PM reading: *jam 8 malem* ("8 at night") → `08:00`,
  *ntar malem jam 9* → `18:00`.
- **Shortened free text.** *lagu-lagu Sheila on 7* → query `Sheila`, *dangdut koplo* → `koplo`.

Most of these are format errors that constrained decoding (a JSON grammar at sampling time) or a higher-precision
quantization would likely fix. Neither was tried here: picking the quantization by its score on the test set would
be tuning on the test set.

## 2. Apple's model: no language rejections, but guardrail false positives

`SystemLanguageModel.default` reported as available, with a supported-language list that has no Indonesian or Malay
(`runs/apple_availability.json`; device locale `en_ID`). Even so, **no command was rejected as an unsupported
language** in either mode: the model answered every Indonesian, Malay and code-switched command.

The rejections that did happen (4 guided, 5 plain text) are all `guardrailViolation` or `refusal`, on harmless
commands:

- *Setel alarm jam 7 malam untuk minum obat* (alarm to take medicine)
- *Tolong ingatkan saya menjemput anak di sekolah pukul 13.00* (remind me to pick up my child from school)
- *Bawa saya ke KLCC* (take me to KLCC), *arahin ke rumah Bang Udin dong* (directions to Bang Udin's house)

These look like safety filters misfiring on unfamiliar language. Formal Indonesian triggers them most often.
Rejections are recorded as they happened and not retried.

## 3. Apple's model: where the answers go wrong

**Normalizing into the schema (plain text).** The model often copies the user's words instead of mapping them to
the schema's values: `"date": "sabtu"`, `"hari ini"`, `"jumaat"`, `"lusa"` instead of `saturday`, `today`,
`friday`, `day_after_tomorrow`. Date is its most common slot error (8). Guided generation removes this class by
construction, since the date can only be one of the allowed values. Then it picks the wrong one instead: *Isnin*
(Monday) → `today`, *lusa* (day after tomorrow) → `tomorrow`.

**Duration arithmetic (both modes).** Converting to seconds fails often: *15 menit* → `15`, *2 jam* → `120` or
`720`, *20 minit* → `120`, *25 menit* → `150`. In guided mode it falls back to `300` for many different durations
(9 wrong durations; 1 jam, 25 menit, satu jam setengah and 30 detik all became 300).

**Messaging read as alarms (guided).** Guided mode mistakes 6 messaging commands for alarms or reminders, mostly
when the message mentions a time or plan: *WA ke group kantor: guys meeting dipindah ke jam 3* → `set_alarm 15:00`,
*wa nyokap gw dong, bilang gw pulang telat* → `set_alarm 07:30`. Plain text makes this mistake once. One possible
cause is that the structured output pushes the model to commit to an action early, before it has read the whole
command. This is a guess; I didn't test it.

**Extra slots.** Both modes add slots the convention leaves out, like `call_type: "voice"` when no call type was
asked for, or a `label` that repeats the command. Some of these are reasonable readings that differ from this test
set's labeling rules (see Limitations in the README).

## 4. Guided vs plain text

Guided generation is the way Apple intends structured output to be used, and it raises valid output and
removes the copied-date errors. It still scores lower on exact match here (54% vs 63%), mainly because of the
messaging-as-alarm confusion and the `300` second fallback, and it is slower (4.3 s vs 1.8 s per command). One
practical note: on macOS 27 the on-device model rejects regex generation guides
(`LanguageModelError.unsupportedGenerationGuide`), so the time slot is guided by description only.

## 5. Latency on the MacBook Air M1 (8 GB)

| Backend | Median latency | Tokens/s |
|---|---|---|
| Qwen3 MLX 4-bit (Swift) | 2.2 s | 47.5 (decode only) |
| Apple, guided | 4.3 s | 7.0 (whole call) |
| Apple, plain text | 1.8 s | 16.4 (whole call) |

The tokens/s numbers aren't directly comparable: MLX reports decode speed only, while Apple reports output
tokens over the whole call, including prompt processing.

## What this means

On this test set, a general on-device model that doesn't officially support Indonesian or Malay still answers
those commands, but it misses about 4 in 10 on exact match. Its errors are mostly schema mapping (dates, durations),
plus guardrail false positives on everyday requests. A 1.7B model fine-tuned on the task closes most of that gap at
bf16 (91%). At 4-bit it keeps most of the gain (75%) in under 1 GB, and most of what it loses is JSON formatting
rather than understanding. The caveats in the README apply: the test set is small and synthetic, and it is labeled
with conventions the fine-tuned model was trained on.
