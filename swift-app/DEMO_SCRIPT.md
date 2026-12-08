# 30-second screen recording

**Goal:** show the same Indonesian/Malay commands going through both on-device models side by side, with the
action card, raw JSON and latency visible. Keep the tone neutral: this is a gap analysis, not a takedown.

**Before recording**
- Close other apps (8 GB RAM). Launch `AssistantApp` and wait until both status dots are green
  (Qwen3 "ready", Apple "ready"). Run one command first so both models are warm.
- Backend picker on **Both**. Window about 1280×720. Turn on "Show mouse clicks" in the recorder if available.
- The example buttons are demo sentences that are in neither the train nor the test split.

| Time | On screen | Caption / voice-over |
|---|---|---|
| 0–4 s | App window, both status dots green. Point at the status line ("Indonesian not supported"). | "Two on-device models on a MacBook Air M1: Apple's Foundation Model and a 1.7B Qwen3 I fine-tuned, both running locally." |
| 4–11 s | Click **bangunin aku jam setengah 7 besok pagi**. Both cards appear. | "Jakarta slang: 'wake me up at half past six tomorrow morning'. Note *setengah 7* means 06:30." |
| 11–18 s | Click **chat si Dimas di telegram, bilang meeting diundur**. Point at the raw JSON and latency. | "Code-switched messaging: recipient, message and app as structured JSON, with latency per model." |
| 18–24 s | Click **Bawa saya ke Pavilion KL, naik LRT.** | "Malay navigation, with the transit mode." |
| 24–30 s | Cut to `results/results.md`, the exact match by style table. | "On 100 held-out commands: exact match per language style. Full results and limitations are in the repo." |

**Rules for an honest recording**
- Don't retake until a model gets an example right. Record the first take of each example.
- If Apple's model rejects a command (an orange "Rejected" card), keep it in: that's the finding.
- If you narrate the numbers, read them from `results/results.md`. Don't round them up.
