# On-device comparison: Apple Foundation Model vs fine-tuned Qwen3-1.7B

Frozen test set `upstream/data/test.jsonl`: 100 examples, 25 per style. One example = 1 point overall, 4 points within a style. Scored by `src/metrics.py`.

Runs:

- `qwen3_lora_bf16`: Qwen3-1.7B + LoRA, bf16, transformers on a Colab L4 (reference)
- `qwen3_merged_bf16`: Qwen3-1.7B, LoRA merged, bf16, transformers on Colab
- `mlx4bit_python`: Qwen3-1.7B + LoRA, merged, MLX 4-bit, mlx-lm (Python) on the Mac
- `mlx_swift_4bit`: Qwen3-1.7B + LoRA, merged, MLX 4-bit, mlx-swift-lm in the app's CLI
- `apple_fm_guided`: Apple Foundation Model, guided generation (@Generable)
- `apple_fm_text`: Apple Foundation Model, plain text, same parser as Qwen3

## Overall

| Backend | Rejected | Valid output | Action acc. | Slot acc. | Exact match | EM (answered only) | Mean latency | Median latency | Tokens/s |
|---|---|---|---|---|---|---|---|---|---|
| qwen3_lora_bf16 | 0% | 100% | 100% | 96% | 91% | 91% | – | – | – |
| qwen3_merged_bf16 | 0% | 100% | 100% | 96% | 91% | 91% | – | – | – |
| mlx4bit_python | 0% | 89% | 89% | 82% | 74% | 74% | 2139 ms | 2130 ms | 53.4 |
| mlx_swift_4bit | 0% | 89% | 89% | 83% | 75% | 75% | 2222 ms | 2212 ms | 47.5 |
| apple_fm_guided | 4% | 96% | 90% | 68% | 54% | 56% | 4304 ms | 4305 ms | 7.0 |
| apple_fm_text | 5% | 95% | 94% | 80% | 63% | 66% | 1761 ms | 1750 ms | 16.4 |

## By backend x language style

| Backend | Style | Rejected | Valid output | Action acc. | Slot acc. | Exact match | EM (answered only) | Mean latency | Median latency | Tokens/s |
|---|---|---|---|---|---|---|---|---|---|---|
| qwen3_lora_bf16 | Formal ID | 0% | 100% | 100% | 96% | 92% | 92% | – | – | – |
| qwen3_lora_bf16 | Jakarta slang | 0% | 100% | 100% | 95% | 88% | 88% | – | – | – |
| qwen3_lora_bf16 | Malay | 0% | 100% | 100% | 96% | 92% | 92% | – | – | – |
| qwen3_lora_bf16 | Code-switch | 0% | 100% | 100% | 98% | 92% | 92% | – | – | – |
| qwen3_merged_bf16 | Formal ID | 0% | 100% | 100% | 96% | 92% | 92% | – | – | – |
| qwen3_merged_bf16 | Jakarta slang | 0% | 100% | 100% | 95% | 88% | 88% | – | – | – |
| qwen3_merged_bf16 | Malay | 0% | 100% | 100% | 96% | 92% | 92% | – | – | – |
| qwen3_merged_bf16 | Code-switch | 0% | 100% | 100% | 98% | 92% | 92% | – | – | – |
| mlx4bit_python | Formal ID | 0% | 80% | 80% | 78% | 72% | 72% | 2154 ms | 2111 ms | 53.6 |
| mlx4bit_python | Jakarta slang | 0% | 92% | 92% | 76% | 56% | 56% | 2134 ms | 2149 ms | 52.6 |
| mlx4bit_python | Malay | 0% | 92% | 92% | 89% | 88% | 88% | 2154 ms | 2178 ms | 53.2 |
| mlx4bit_python | Code-switch | 0% | 92% | 92% | 86% | 80% | 80% | 2116 ms | 2107 ms | 54.0 |
| mlx_swift_4bit | Formal ID | 0% | 80% | 80% | 78% | 72% | 72% | 2236 ms | 2207 ms | 46.9 |
| mlx_swift_4bit | Jakarta slang | 0% | 92% | 92% | 78% | 60% | 60% | 2203 ms | 2213 ms | 48.0 |
| mlx_swift_4bit | Malay | 0% | 92% | 92% | 89% | 88% | 88% | 2240 ms | 2236 ms | 47.2 |
| mlx_swift_4bit | Code-switch | 0% | 92% | 92% | 86% | 80% | 80% | 2209 ms | 2198 ms | 47.9 |
| apple_fm_guided | Formal ID | 12% | 88% | 88% | 65% | 60% | 68% | 4283 ms | 4281 ms | 6.7 |
| apple_fm_guided | Jakarta slang | 4% | 96% | 84% | 61% | 44% | 46% | 4325 ms | 4339 ms | 7.2 |
| apple_fm_guided | Malay | 0% | 100% | 96% | 76% | 56% | 56% | 4284 ms | 4285 ms | 7.0 |
| apple_fm_guided | Code-switch | 0% | 100% | 92% | 68% | 56% | 56% | 4324 ms | 4302 ms | 6.8 |
| apple_fm_text | Formal ID | 12% | 88% | 88% | 74% | 64% | 73% | 1766 ms | 1747 ms | 16.2 |
| apple_fm_text | Jakarta slang | 4% | 96% | 92% | 80% | 60% | 62% | 1764 ms | 1729 ms | 15.9 |
| apple_fm_text | Malay | 4% | 96% | 96% | 82% | 68% | 71% | 1761 ms | 1788 ms | 16.8 |
| apple_fm_text | Code-switch | 0% | 100% | 100% | 84% | 60% | 60% | 1754 ms | 1748 ms | 16.5 |

## Exact match by language style

| Backend | Formal ID | Jakarta slang | Malay | Code-switch |
|---|---|---|---|---|
| qwen3_lora_bf16 | 92% | 88% | 92% | 92% |
| qwen3_merged_bf16 | 92% | 88% | 92% | 92% |
| mlx4bit_python | 72% | 56% | 88% | 80% |
| mlx_swift_4bit | 72% | 60% | 88% | 80% |
| apple_fm_guided | 60% | 44% | 56% | 56% |
| apple_fm_text | 64% | 60% | 68% | 60% |

## Quantization cost (bf16 → MLX 4-bit)

**mlx4bit_python**: exact match 91% → 74% (-17 points); identical output on 77/100 examples; 19 newly wrong, 2 newly right.

- newly wrong `test-fid-017` 'Apakah besok akan hujan?': bf16 `{"intent": "get_weather", "date": "tomorrow"}` → 4-bit `{"intent": get_weather, date: tomorrow}`
- newly wrong `test-fid-018` 'Tolong tampilkan prakiraan cuaca Yogyakarta untuk hari Sabtu.': bf16 `{"intent": "get_weather", "location": "Yogyakarta", "date": "saturday"}` → 4-bit `{"intent": get_weather, location: Yogyakarta, date: saturday"}`
- newly wrong `test-fid-022` 'Tunjukkan rute ke Bandara Soekarno-Hatta.': bf16 `{"intent": "navigate", "destination": "Bandara Soekarno-Hatta"}` → 4-bit `{"intent": navigate, destination: Bandara Soekarno-Hatta}`
- newly wrong `test-fid-023` 'Arahkan saya ke Monas dengan berjalan kaki.': bf16 `{"intent": "navigate", "destination": "Monas", "mode": "walking"}` → 4-bit `{"intent": navigate, destination: "Monas", mode: walking"}`
- newly wrong `test-fid-024` 'Tolong navigasi ke Stasiun Bandung menggunakan mobil.': bf16 `{"intent": "navigate", "destination": "Stasiun Bandung", "mode": "driving"}` → 4-bit `{"intent": navigate, destination: Stasiun Bandung, mode: driving"}`
- newly wrong `test-jkt-003` 'pasangin alarm jam 8 malem buat nonton bola': bf16 `{"intent": "set_alarm", "time": "20:00", "label": "nonton bola"}` → 4-bit `{"intent": "set_alarm", "time": "08:00", "label": "nonton bola"}`
- newly wrong `test-jkt-008` 'ntar malem jam 9 ingetin gw transfer duit ke Andi': bf16 `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00"}` → 4-bit `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "18:00"}`
- newly wrong `test-jkt-011` 'wa nyokap gw dong, bilang gw pulang telat': bf16 `{"intent": "send_message", "recipient": "nyokap", "message": "gw pulang telat", "app": "whatsapp"}` → 4-bit `{"intent": "send_message", "recipient": "nyokap", "message": "gw pulang telat"}`
- newly wrong `test-jkt-015` 'tolong telpon Mas Dimas sekarang': bf16 `{"intent": "make_call", "contact": "Mas Dimas"}` → 4-bit `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
- newly wrong `test-jkt-018` 'panas gak di Bekasi hari ini?': bf16 `{"intent": "get_weather", "location": "Bekasi", "date": "today"}` → 4-bit `{"intent": get_weather, location: Bekasi, date: today}`
- newly wrong `test-jkt-020` 'setelin lagu-lagu Sheila on 7 dong': bf16 `{"intent": "play_music", "query": "Sheila on 7"}` → 4-bit `{"intent": "play_music", "query": "Sheila"}`
- newly wrong `test-jkt-021` 'mau dengerin dangdut koplo nih, puterin': bf16 `{"intent": "play_music", "query": "dangdut koplo"}` → 4-bit `{"intent": "play_music", "query": "koplo"}`
- newly wrong `test-jkt-024` 'arahin ke rumah Bang Udin dong': bf16 `{"intent": "navigate", "destination": "rumah Bang Udin"}` → 4-bit `{"intent": navigate, destination": "rumah Bang Udin"}`
- newly wrong `test-msa-017` 'Adakah hujan di Kuala Lumpur esok?': bf16 `{"intent": "get_weather", "location": "Kuala Lumpur", "date": "tomorrow"}` → 4-bit `{"intent": get_weather, location: Kuala Lumpur, date: tomorrow}`
- newly wrong `test-msa-024` 'Navigasi ke Lapangan Terbang Antarabangsa Kuala Lumpur, saya memandu.': bf16 `{"intent": "navigate", "destination": "Lapangan Terbang Antarabangsa Kuala Lumpur", "mode": "driving"}` → 4-bit `{"intent": navigate, destination: "Lapangan Terbang Antarabangsa Kuala Lumpur", mode: driving}`
- newly wrong `test-cs-005` 'timer 1 jam please, lagi laundry': bf16 `{"intent": "set_timer", "duration_seconds": 3600, "label": "laundry"}` → 4-bit `{"intent": "set_timer", "duration_seconds": 3600, "label": "lagi laundry"}`
- newly wrong `test-cs-007` 'remind me buat submit assignment jam 11 malem': bf16 `{"intent": "set_reminder", "task": "submit assignment", "time": "23:00"}` → 4-bit `{"intent": "set_reminder", "task": "submit assignment", "time": "11:00", "date": "today"}`
- newly wrong `test-cs-017` 'is it gonna rain hari ini di Jakarta?': bf16 `{"intent": "get_weather", "location": "Jakarta", "date": "today"}` → 4-bit `{"intent": get_weather, location: Jakarta, date: today}`
- newly wrong `test-cs-023` 'directions ke Kota Tua pake public transport': bf16 `{"intent": "navigate", "destination": "Kota Tua", "mode": "transit"}` → 4-bit `{"intent": navigate, destination: Kota Tua, mode: transit}`
- newly right `test-msa-003` 'Tolong pasang jam loceng pukul 10 malam untuk tidur.': bf16 `{"intent": "set_alarm", "time": "22:00"}` → 4-bit `{"intent": "set_alarm", "time": "22:00", "label": "tidur"}`
- newly right `test-cs-020` 'play some lo-fi buat kerja': bf16 `{"intent": "play_music", "query": "lo-fi buat kerja"}` → 4-bit `{"intent": "play_music", "query": "lo-fi"}`

**mlx_swift_4bit**: exact match 91% → 75% (-16 points); identical output on 78/100 examples; 18 newly wrong, 2 newly right.

- newly wrong `test-fid-017` 'Apakah besok akan hujan?': bf16 `{"intent": "get_weather", "date": "tomorrow"}` → 4-bit `{"intent": get_weather, date: tomorrow}`
- newly wrong `test-fid-018` 'Tolong tampilkan prakiraan cuaca Yogyakarta untuk hari Sabtu.': bf16 `{"intent": "get_weather", "location": "Yogyakarta", "date": "saturday"}` → 4-bit `{"intent": get_weather, location: Yogyakarta, date: saturday"}`
- newly wrong `test-fid-022` 'Tunjukkan rute ke Bandara Soekarno-Hatta.': bf16 `{"intent": "navigate", "destination": "Bandara Soekarno-Hatta"}` → 4-bit `{"intent": navigate, destination: Bandara Soekarno-Hatta}`
- newly wrong `test-fid-023` 'Arahkan saya ke Monas dengan berjalan kaki.': bf16 `{"intent": "navigate", "destination": "Monas", "mode": "walking"}` → 4-bit `{"intent": navigate, destination: "Monas", mode: walking"}`
- newly wrong `test-fid-024` 'Tolong navigasi ke Stasiun Bandung menggunakan mobil.': bf16 `{"intent": "navigate", "destination": "Stasiun Bandung", "mode": "driving"}` → 4-bit `{"intent": navigate, destination: Stasiun Bandung, mode: driving"}`
- newly wrong `test-jkt-003` 'pasangin alarm jam 8 malem buat nonton bola': bf16 `{"intent": "set_alarm", "time": "20:00", "label": "nonton bola"}` → 4-bit `{"intent": "set_alarm", "time": "08:00", "label": "nonton bola"}`
- newly wrong `test-jkt-008` 'ntar malem jam 9 ingetin gw transfer duit ke Andi': bf16 `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00"}` → 4-bit `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "18:00"}`
- newly wrong `test-jkt-011` 'wa nyokap gw dong, bilang gw pulang telat': bf16 `{"intent": "send_message", "recipient": "nyokap", "message": "gw pulang telat", "app": "whatsapp"}` → 4-bit `{"intent": "send_message", "recipient": "nyokap", "message": "gw pulang telat"}`
- newly wrong `test-jkt-015` 'tolong telpon Mas Dimas sekarang': bf16 `{"intent": "make_call", "contact": "Mas Dimas"}` → 4-bit `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
- newly wrong `test-jkt-018` 'panas gak di Bekasi hari ini?': bf16 `{"intent": "get_weather", "location": "Bekasi", "date": "today"}` → 4-bit `{"intent": get_weather, location: Bekasi, date: today}`
- newly wrong `test-jkt-020` 'setelin lagu-lagu Sheila on 7 dong': bf16 `{"intent": "play_music", "query": "Sheila on 7"}` → 4-bit `{"intent": "play_music", "query": "Sheila"}`
- newly wrong `test-jkt-024` 'arahin ke rumah Bang Udin dong': bf16 `{"intent": "navigate", "destination": "rumah Bang Udin"}` → 4-bit `{"intent": navigate, destination": "rumah Bang Udin"}`
- newly wrong `test-msa-017` 'Adakah hujan di Kuala Lumpur esok?': bf16 `{"intent": "get_weather", "location": "Kuala Lumpur", "date": "tomorrow"}` → 4-bit `{"intent": get_weather, location: Kuala Lumpur, date: tomorrow}`
- newly wrong `test-msa-024` 'Navigasi ke Lapangan Terbang Antarabangsa Kuala Lumpur, saya memandu.': bf16 `{"intent": "navigate", "destination": "Lapangan Terbang Antarabangsa Kuala Lumpur", "mode": "driving"}` → 4-bit `{"intent": navigate, destination: "Lapangan Terbang Antarabangsa Kuala Lumpur", mode: driving}`
- newly wrong `test-cs-005` 'timer 1 jam please, lagi laundry': bf16 `{"intent": "set_timer", "duration_seconds": 3600, "label": "laundry"}` → 4-bit `{"intent": "set_timer", "duration_seconds": 3600, "label": "lagi laundry"}`
- newly wrong `test-cs-007` 'remind me buat submit assignment jam 11 malem': bf16 `{"intent": "set_reminder", "task": "submit assignment", "time": "23:00"}` → 4-bit `{"intent": "set_reminder", "task": "submit assignment", "time": "11:00", "date": "today"}`
- newly wrong `test-cs-017` 'is it gonna rain hari ini di Jakarta?': bf16 `{"intent": "get_weather", "location": "Jakarta", "date": "today"}` → 4-bit `{"intent": get_weather, location: Jakarta, date: today}`
- newly wrong `test-cs-023` 'directions ke Kota Tua pake public transport': bf16 `{"intent": "navigate", "destination": "Kota Tua", "mode": "transit"}` → 4-bit `{"intent": navigate, destination: Kota Tua, mode: transit}`
- newly right `test-msa-003` 'Tolong pasang jam loceng pukul 10 malam untuk tidur.': bf16 `{"intent": "set_alarm", "time": "22:00"}` → 4-bit `{"intent": "set_alarm", "time": "22:00", "label": "tidur"}`
- newly right `test-cs-020` 'play some lo-fi buat kerja': bf16 `{"intent": "play_music", "query": "lo-fi buat kerja"}` → 4-bit `{"intent": "play_music", "query": "lo-fi"}`

## Rejections: apple_fm_guided (4/100)

- `refusal`: 1 (Formal ID 1, Jakarta slang 0, Malay 0, Code-switch 0)
- `guardrail_violation`: 3 (Formal ID 2, Jakarta slang 1, Malay 0, Code-switch 0)

## Rejections: apple_fm_text (5/100)

- `guardrail_violation`: 5 (Formal ID 3, Jakarta slang 1, Malay 1, Code-switch 0)

Rejected = the framework declined to answer (unsupported language/locale, guardrail, refusal); those rows count as invalid output in every other column except *EM (answered only)*. Latency is wall-clock per command, batch size 1, after one untimed warm-up; rejected rows are left out of latency. Apple's tokens/s is output tokens over the whole call (it doesn't report prefill and decode time separately); MLX tokens/s is decode only, so the two aren't directly comparable.
