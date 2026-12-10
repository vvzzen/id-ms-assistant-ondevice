# Error analysis: `mlx_swift_4bit.jsonl`

## Failure types by style (count of examples)

| Style | invalid JSON | wrong action | wrong slot value | missing slot | extra slot | all failures |
|---|---|---|---|---|---|---|
| formal_id | 5 | 0 | 2 | 0 | 0 | 7/25 |
| jakarta_slang | 2 | 0 | 5 | 1 | 2 | 10/25 |
| malay | 2 | 0 | 1 | 0 | 0 | 3/25 |
| code_switch | 2 | 0 | 2 | 0 | 1 | 5/25 |

## Action confusions (gold → predicted)

- none

## Slot errors (when the action was right)

- time (wrong): 6
- duration_seconds (wrong): 2
- date (extra): 2
- app (missing): 1
- call_type (extra): 1
- query (wrong): 1
- label (extra): 1
- label (wrong): 1
- time (extra): 1

## Versus `qwen3_merged_bf16.jsonl`

- fixed by fine-tuning: 2
- regressed: 18
- still failing in both: 7

### Regressions

- `test-fid-017` 'Apakah besok akan hujan?': `{"intent": get_weather, date: tomorrow}`
- `test-fid-018` 'Tolong tampilkan prakiraan cuaca Yogyakarta untuk hari Sabtu.': `{"intent": get_weather, location: Yogyakarta, date: saturday"}`
- `test-fid-022` 'Tunjukkan rute ke Bandara Soekarno-Hatta.': `{"intent": navigate, destination: Bandara Soekarno-Hatta}`
- `test-fid-023` 'Arahkan saya ke Monas dengan berjalan kaki.': `{"intent": navigate, destination: "Monas", mode: walking"}`
- `test-fid-024` 'Tolong navigasi ke Stasiun Bandung menggunakan mobil.': `{"intent": navigate, destination: Stasiun Bandung, mode: driving"}`
- `test-jkt-003` 'pasangin alarm jam 8 malem buat nonton bola': `{"intent": "set_alarm", "time": "08:00", "label": "nonton bola"}`
- `test-jkt-008` 'ntar malem jam 9 ingetin gw transfer duit ke Andi': `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "18:00"}`
- `test-jkt-011` 'wa nyokap gw dong, bilang gw pulang telat': `{"intent": "send_message", "recipient": "nyokap", "message": "gw pulang telat"}`
- `test-jkt-015` 'tolong telpon Mas Dimas sekarang': `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
- `test-jkt-018` 'panas gak di Bekasi hari ini?': `{"intent": get_weather, location: Bekasi, date: today}`
- `test-jkt-020` 'setelin lagu-lagu Sheila on 7 dong': `{"intent": "play_music", "query": "Sheila"}`
- `test-jkt-024` 'arahin ke rumah Bang Udin dong': `{"intent": navigate, destination": "rumah Bang Udin"}`
- `test-msa-017` 'Adakah hujan di Kuala Lumpur esok?': `{"intent": get_weather, location: Kuala Lumpur, date: tomorrow}`
- `test-msa-024` 'Navigasi ke Lapangan Terbang Antarabangsa Kuala Lumpur, saya memandu.': `{"intent": navigate, destination: "Lapangan Terbang Antarabangsa Kuala Lumpur", mode: driving}`
- `test-cs-005` 'timer 1 jam please, lagi laundry': `{"intent": "set_timer", "duration_seconds": 3600, "label": "lagi laundry"}`
- `test-cs-007` 'remind me buat submit assignment jam 11 malem': `{"intent": "set_reminder", "task": "submit assignment", "time": "11:00", "date": "today"}`
- `test-cs-017` 'is it gonna rain hari ini di Jakarta?': `{"intent": get_weather, location: Jakarta, date: today}`
- `test-cs-023` 'directions ke Kota Tua pake public transport': `{"intent": navigate, destination: Kota Tua, mode: transit}`

## All failing examples

### formal_id (7)

- `test-fid-002` **Setel alarm jam 7 malam untuk minum obat.**
  - gold: `{"intent": "set_alarm", "label": "minum obat", "time": "19:00"}`
  - output: `{"intent": "set_alarm", "time": "07:00", "label": "minum obat"}`
  - wrong slot value — time: gold='19:00' pred='07:00'
- `test-fid-003` **Bangunkan saya pukul setengah enam pada hari Senin.**
  - gold: `{"date": "monday", "intent": "set_alarm", "time": "05:30"}`
  - output: `{"intent": "set_alarm", "time": "06:30", "date": "monday"}`
  - wrong slot value — time: gold='05:30' pred='06:30'
- `test-fid-017` **Apakah besok akan hujan?**
  - gold: `{"date": "tomorrow", "intent": "get_weather"}`
  - output: `{"intent": get_weather, date: tomorrow}`
  - invalid JSON — date: gold='tomorrow' pred=None
- `test-fid-018` **Tolong tampilkan prakiraan cuaca Yogyakarta untuk hari Sabtu.**
  - gold: `{"date": "saturday", "intent": "get_weather", "location": "Yogyakarta"}`
  - output: `{"intent": get_weather, location: Yogyakarta, date: saturday"}`
  - invalid JSON — date: gold='saturday' pred=None; location: gold='Yogyakarta' pred=None
- `test-fid-022` **Tunjukkan rute ke Bandara Soekarno-Hatta.**
  - gold: `{"destination": "Bandara Soekarno-Hatta", "intent": "navigate"}`
  - output: `{"intent": navigate, destination: Bandara Soekarno-Hatta}`
  - invalid JSON — destination: gold='Bandara Soekarno-Hatta' pred=None
- `test-fid-023` **Arahkan saya ke Monas dengan berjalan kaki.**
  - gold: `{"destination": "Monas", "intent": "navigate", "mode": "walking"}`
  - output: `{"intent": navigate, destination: "Monas", mode: walking"}`
  - invalid JSON — destination: gold='Monas' pred=None; mode: gold='walking' pred=None
- `test-fid-024` **Tolong navigasi ke Stasiun Bandung menggunakan mobil.**
  - gold: `{"destination": "Stasiun Bandung", "intent": "navigate", "mode": "driving"}`
  - output: `{"intent": navigate, destination: Stasiun Bandung, mode: driving"}`
  - invalid JSON — destination: gold='Stasiun Bandung' pred=None; mode: gold='driving' pred=None

### jakarta_slang (10)

- `test-jkt-002` **alarm jam setengah 5 pagi dong, mau sahur**
  - gold: `{"intent": "set_alarm", "label": "sahur", "time": "04:30"}`
  - output: `{"intent": "set_alarm", "time": "05:30", "label": "sahur"}`
  - wrong slot value — time: gold='04:30' pred='05:30'
- `test-jkt-003` **pasangin alarm jam 8 malem buat nonton bola**
  - gold: `{"intent": "set_alarm", "label": "nonton bola", "time": "20:00"}`
  - output: `{"intent": "set_alarm", "time": "08:00", "label": "nonton bola"}`
  - wrong slot value — time: gold='20:00' pred='08:00'
- `test-jkt-006` **bentar, setel timer sejam setengah**
  - gold: `{"duration_seconds": 5400, "intent": "set_timer"}`
  - output: `{"intent": "set_timer", "duration_seconds": 1800}`
  - wrong slot value — duration_seconds: gold=5400 pred=1800
- `test-jkt-008` **ntar malem jam 9 ingetin gw transfer duit ke Andi**
  - gold: `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00"}`
  - output: `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "18:00"}`
  - wrong slot value — time: gold='21:00' pred='18:00'
- `test-jkt-011` **wa nyokap gw dong, bilang gw pulang telat**
  - gold: `{"app": "whatsapp", "intent": "send_message", "message": "gw pulang telat", "recipient": "nyokap"}`
  - output: `{"intent": "send_message", "recipient": "nyokap", "message": "gw pulang telat"}`
  - missing slot — app: gold='whatsapp' pred=None
- `test-jkt-015` **tolong telpon Mas Dimas sekarang**
  - gold: `{"contact": "Mas Dimas", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
  - extra slot — call_type: gold=None pred='voice'
- `test-jkt-016` **ujan gak ya ntar sore?**
  - gold: `{"intent": "get_weather"}`
  - output: `{"intent": "get_weather", "date": "sore"}`
  - extra slot — date: gold=None pred='sore'
- `test-jkt-018` **panas gak di Bekasi hari ini?**
  - gold: `{"date": "today", "intent": "get_weather", "location": "Bekasi"}`
  - output: `{"intent": get_weather, location: Bekasi, date: today}`
  - invalid JSON — date: gold='today' pred=None; location: gold='Bekasi' pred=None
- `test-jkt-020` **setelin lagu-lagu Sheila on 7 dong**
  - gold: `{"intent": "play_music", "query": "Sheila on 7"}`
  - output: `{"intent": "play_music", "query": "Sheila"}`
  - wrong slot value — query: gold='Sheila on 7' pred='Sheila'
- `test-jkt-024` **arahin ke rumah Bang Udin dong**
  - gold: `{"destination": "rumah Bang Udin", "intent": "navigate"}`
  - output: `{"intent": navigate, destination": "rumah Bang Udin"}`
  - invalid JSON — destination: gold='rumah Bang Udin' pred=None

### malay (3)

- `test-msa-006` **Pasang pemasa satu jam setengah.**
  - gold: `{"duration_seconds": 5400, "intent": "set_timer"}`
  - output: `{"intent": "set_timer", "duration_seconds": 3600, "label": "pemasa"}`
  - wrong slot value — duration_seconds: gold=5400 pred=3600; label: gold=None pred='pemasa'
- `test-msa-017` **Adakah hujan di Kuala Lumpur esok?**
  - gold: `{"date": "tomorrow", "intent": "get_weather", "location": "Kuala Lumpur"}`
  - output: `{"intent": get_weather, location: Kuala Lumpur, date: tomorrow}`
  - invalid JSON — date: gold='tomorrow' pred=None; location: gold='Kuala Lumpur' pred=None
- `test-msa-024` **Navigasi ke Lapangan Terbang Antarabangsa Kuala Lumpur, saya memandu.**
  - gold: `{"destination": "Lapangan Terbang Antarabangsa Kuala Lumpur", "intent": "navigate", "mode": "driving"}`
  - output: `{"intent": navigate, destination: "Lapangan Terbang Antarabangsa Kuala Lumpur", mode: driving}`
  - invalid JSON — destination: gold='Lapangan Terbang Antarabangsa Kuala Lumpur' pred=None; mode: gold='driving' pred=None

### code_switch (5)

- `test-cs-005` **timer 1 jam please, lagi laundry**
  - gold: `{"duration_seconds": 3600, "intent": "set_timer", "label": "laundry"}`
  - output: `{"intent": "set_timer", "duration_seconds": 3600, "label": "lagi laundry"}`
  - wrong slot value — label: gold='laundry' pred='lagi laundry'
- `test-cs-007` **remind me buat submit assignment jam 11 malem**
  - gold: `{"intent": "set_reminder", "task": "submit assignment", "time": "23:00"}`
  - output: `{"intent": "set_reminder", "task": "submit assignment", "time": "11:00", "date": "today"}`
  - wrong slot value — time: gold='23:00' pred='11:00'; date: gold=None pred='today'
- `test-cs-017` **is it gonna rain hari ini di Jakarta?**
  - gold: `{"date": "today", "intent": "get_weather", "location": "Jakarta"}`
  - output: `{"intent": get_weather, location: Jakarta, date: today}`
  - invalid JSON — date: gold='today' pred=None; location: gold='Jakarta' pred=None
- `test-cs-023` **directions ke Kota Tua pake public transport**
  - gold: `{"destination": "Kota Tua", "intent": "navigate", "mode": "transit"}`
  - output: `{"intent": navigate, destination: Kota Tua, mode: transit}`
  - invalid JSON — destination: gold='Kota Tua' pred=None; mode: gold='transit' pred=None
- `test-cs-025` **remind me to angkat jemuran in the afternoon**
  - gold: `{"intent": "set_reminder", "task": "angkat jemuran"}`
  - output: `{"intent": "set_reminder", "task": "angkat jemuran", "time": "afternoon"}`
  - extra slot — time: gold=None pred='afternoon'

