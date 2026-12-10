# Error analysis: `apple_fm_text.jsonl`

## Failure types by style (count of examples)

| Style | invalid JSON | wrong action | wrong slot value | missing slot | extra slot | all failures |
|---|---|---|---|---|---|---|
| formal_id | 3 | 0 | 4 | 1 | 1 | 9/25 |
| jakarta_slang | 1 | 1 | 4 | 0 | 4 | 10/25 |
| malay | 1 | 0 | 6 | 0 | 1 | 8/25 |
| code_switch | 0 | 0 | 6 | 0 | 4 | 10/25 |

## Action confusions (gold → predicted)

- send_message → set_reminder: 1

## Slot errors (when the action was right)

- date (wrong): 8
- time (wrong): 5
- time (extra): 5
- label (extra): 3
- duration_seconds (wrong): 3
- task (wrong): 2
- label (wrong): 2
- call_type (extra): 2
- app (missing): 1
- date (extra): 1
- contact (wrong): 1
- location (extra): 1
- recipient (wrong): 1
- query (wrong): 1

## Versus `qwen3_merged_bf16.jsonl`

- fixed by fine-tuning: 4
- regressed: 32
- still failing in both: 5

### Regressions

- `test-fid-001` 'Tolong pasang alarm pukul 05.30 besok pagi.': `{"intent": "set_alarm", "time": "05:30", "date": "tomorrow", "label": "besok pagi"}`
- `test-fid-005` 'Mohon pasang timer 2 jam untuk memanggang kue.': `{"intent": "set_timer", "duration_seconds": 720, "label": "memanggang kue"}`
- `test-fid-008` 'Tolong ingatkan saya menjemput anak di sekolah pukul 13.00.': ``
- `test-fid-009` 'Buat pengingat untuk rapat dengan klien pada hari Kamis pukul 9 pagi.': `{"intent": "set_reminder", "task": "rakit dengan klien", "time": "09:00", "date": "hari ini"}`
- `test-fid-011` 'Tolong kirimkan SMS kepada Ibu: saya sudah sampai di bandara.': `{"intent": "send_message", "recipient": "Ibu", "message": "saya sudah sampai di bandara"}`
- `test-fid-012` 'Kirim pesan ke Dewi, katakan rapatnya ditunda sampai besok.': ``
- `test-fid-018` 'Tolong tampilkan prakiraan cuaca Yogyakarta untuk hari Sabtu.': `{"intent": "get_weather", "location": "Yogyakarta", "date": "sabtu"}`
- `test-fid-025` 'Setel timer sepuluh menit untuk merebus telur.': `{"intent": "set_timer", "duration_seconds": 600, "label": "merabu telur"}`
- `test-jkt-004` 'timer 10 menit dong, gw lagi masak indomie': `{"intent": "set_timer", "duration_seconds": 600, "label": "memasak indomie"}`
- `test-jkt-008` 'ntar malem jam 9 ingetin gw transfer duit ke Andi': `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00", "date": "malam"}`
- `test-jkt-009` 'besok ingetin gw bayar kosan ya': `{"intent": "set_reminder", "task": "bayar kosan", "time": "08:00", "date": "tomorrow"}`
- `test-jkt-010` 'chat si Rina bilangin gw udah otw': `{"intent": "set_reminder", "task": "gw udah otw"}`
- `test-jkt-012` 'kirimin pesen ke Bang Jali, bang besok jadi futsal kagak?': ``
- `test-jkt-013` 'telponin bokap gw dong': `{"intent": "make_call", "contact": "bapak"}`
- `test-jkt-015` 'tolong telpon Mas Dimas sekarang': `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
- `test-jkt-025` 'bangunin gue lusa jam 7 pagi': `{"intent": "set_alarm", "time": "07:00", "date": "lusa", "label": "lusa"}`
- `test-msa-001` 'Kejutkan saya pukul 6 pagi esok.': `{"intent": "set_alarm", "time": "06:30", "date": "tomorrow"}`
- `test-msa-002` 'Set penggera pukul 5.45 pagi hari Isnin.': `{"intent": "set_alarm", "time": "05:45", "date": "senin"}`
- `test-msa-004` 'Tetapkan pemasa selama 20 minit.': `{"intent": "set_timer", "duration_seconds": 120}`
- `test-msa-007` 'Ingatkan saya untuk ambil ubat pukul 8 malam.': `{"intent": "set_reminder", "task": "ambil ubat", "time": "20:45"}`
- `test-msa-008` 'Peringatkan saya hantar laporan kepada bos esok.': `{"intent": "set_reminder", "task": "hantar laporan kepada bos", "time": "00:00", "date": "tomorrow"}`
- `test-msa-009` 'Tolong ingatkan saya bayar bil air hari Jumaat pukul 3 petang.': `{"intent": "set_reminder", "task": "bayar bil air", "time": "15:30", "date": "jumaat"}`
- `test-msa-016` 'Bagaimana cuaca di Johor Bahru hari ini?': `{"intent": "get_weather", "location": "Johor Bahru", "date": "hari ini"}`
- `test-msa-022` 'Bawa saya ke KLCC.': ``
- `test-cs-002` 'tolong set alarm for 5.30 am dong': `{"intent": "set_alarm", "time": "05:30", "label": "5.30 am"}`
- `test-cs-003` 'wake me up jam 7 hari Sabtu ya': `{"intent": "set_alarm", "time": "07:00", "date": "sabtu"}`
- `test-cs-004` 'set timer 25 menit buat pomodoro': `{"intent": "set_timer", "duration_seconds": 150, "label": "pomodoro"}`
- `test-cs-007` 'remind me buat submit assignment jam 11 malem': `{"intent": "set_reminder", "task": "submit assignment", "time": "23:45"}`
- `test-cs-008` 'reminder dong, meeting sama client hari Rabu jam 2 siang': `{"intent": "set_reminder", "task": "meeting sama client hari Rabu jam 2 siang", "time": "14:00", "date": "hari rabu"}`
- `test-cs-009` 'jangan lupa ingetin gw call dentist tomorrow': `{"intent": "set_reminder", "task": "call dentist", "time": "00:00", "date": "tomorrow"}`
- `test-cs-012` 'text my sister, tanya udah makan belum': `{"intent": "send_message", "recipient": "my sister", "message": "tanya udah makan belum"}`
- `test-cs-013` 'call mama sekarang dong': `{"intent": "make_call", "contact": "mama", "call_type": "voice"}`

## All failing examples

### formal_id (9)

- `test-fid-001` **Tolong pasang alarm pukul 05.30 besok pagi.**
  - gold: `{"date": "tomorrow", "intent": "set_alarm", "time": "05:30"}`
  - output: `{"intent": "set_alarm", "time": "05:30", "date": "tomorrow", "label": "besok pagi"}`
  - extra slot — label: gold=None pred='besok pagi'
- `test-fid-003` **Bangunkan saya pukul setengah enam pada hari Senin.**
  - gold: `{"date": "monday", "intent": "set_alarm", "time": "05:30"}`
  - output: ``
  - invalid JSON — date: gold='monday' pred=None; time: gold='05:30' pred=None
- `test-fid-005` **Mohon pasang timer 2 jam untuk memanggang kue.**
  - gold: `{"duration_seconds": 7200, "intent": "set_timer", "label": "memanggang kue"}`
  - output: `{"intent": "set_timer", "duration_seconds": 720, "label": "memanggang kue"}`
  - wrong slot value — duration_seconds: gold=7200 pred=720
- `test-fid-008` **Tolong ingatkan saya menjemput anak di sekolah pukul 13.00.**
  - gold: `{"intent": "set_reminder", "task": "menjemput anak di sekolah", "time": "13:00"}`
  - output: ``
  - invalid JSON — task: gold='menjemput anak di sekolah' pred=None; time: gold='13:00' pred=None
- `test-fid-009` **Buat pengingat untuk rapat dengan klien pada hari Kamis pukul 9 pagi.**
  - gold: `{"date": "thursday", "intent": "set_reminder", "task": "rapat dengan klien", "time": "09:00"}`
  - output: `{"intent": "set_reminder", "task": "rakit dengan klien", "time": "09:00", "date": "hari ini"}`
  - wrong slot value — date: gold='thursday' pred='hari ini'; task: gold='rapat dengan klien' pred='rakit dengan klien'
- `test-fid-011` **Tolong kirimkan SMS kepada Ibu: saya sudah sampai di bandara.**
  - gold: `{"app": "sms", "intent": "send_message", "message": "saya sudah sampai di bandara", "recipient": "Ibu"}`
  - output: `{"intent": "send_message", "recipient": "Ibu", "message": "saya sudah sampai di bandara"}`
  - missing slot — app: gold='sms' pred=None
- `test-fid-012` **Kirim pesan ke Dewi, katakan rapatnya ditunda sampai besok.**
  - gold: `{"intent": "send_message", "message": "rapatnya ditunda sampai besok", "recipient": "Dewi"}`
  - output: ``
  - invalid JSON — message: gold='rapatnya ditunda sampai besok' pred=None; recipient: gold='Dewi' pred=None
- `test-fid-018` **Tolong tampilkan prakiraan cuaca Yogyakarta untuk hari Sabtu.**
  - gold: `{"date": "saturday", "intent": "get_weather", "location": "Yogyakarta"}`
  - output: `{"intent": "get_weather", "location": "Yogyakarta", "date": "sabtu"}`
  - wrong slot value — date: gold='saturday' pred='sabtu'
- `test-fid-025` **Setel timer sepuluh menit untuk merebus telur.**
  - gold: `{"duration_seconds": 600, "intent": "set_timer", "label": "merebus telur"}`
  - output: `{"intent": "set_timer", "duration_seconds": 600, "label": "merabu telur"}`
  - wrong slot value — label: gold='merebus telur' pred='merabu telur'

### jakarta_slang (10)

- `test-jkt-002` **alarm jam setengah 5 pagi dong, mau sahur**
  - gold: `{"intent": "set_alarm", "label": "sahur", "time": "04:30"}`
  - output: `{"intent": "set_alarm", "time": "07:30", "label": "sahur"}`
  - wrong slot value — time: gold='04:30' pred='07:30'
- `test-jkt-004` **timer 10 menit dong, gw lagi masak indomie**
  - gold: `{"duration_seconds": 600, "intent": "set_timer", "label": "masak indomie"}`
  - output: `{"intent": "set_timer", "duration_seconds": 600, "label": "memasak indomie"}`
  - wrong slot value — label: gold='masak indomie' pred='memasak indomie'
- `test-jkt-008` **ntar malem jam 9 ingetin gw transfer duit ke Andi**
  - gold: `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00"}`
  - output: `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00", "date": "malam"}`
  - extra slot — date: gold=None pred='malam'
- `test-jkt-009` **besok ingetin gw bayar kosan ya**
  - gold: `{"date": "tomorrow", "intent": "set_reminder", "task": "bayar kosan"}`
  - output: `{"intent": "set_reminder", "task": "bayar kosan", "time": "08:00", "date": "tomorrow"}`
  - extra slot — time: gold=None pred='08:00'
- `test-jkt-010` **chat si Rina bilangin gw udah otw**
  - gold: `{"intent": "send_message", "message": "gw udah otw", "recipient": "Rina"}`
  - output: `{"intent": "set_reminder", "task": "gw udah otw"}`
  - wrong action — message: gold='gw udah otw' pred=None; recipient: gold='Rina' pred=None
- `test-jkt-012` **kirimin pesen ke Bang Jali, bang besok jadi futsal kagak?**
  - gold: `{"intent": "send_message", "message": "bang besok jadi futsal kagak?", "recipient": "Bang Jali"}`
  - output: ``
  - invalid JSON — message: gold='bang besok jadi futsal kagak?' pred=None; recipient: gold='Bang Jali' pred=None
- `test-jkt-013` **telponin bokap gw dong**
  - gold: `{"contact": "bokap", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "bapak"}`
  - wrong slot value — contact: gold='bokap' pred='bapak'
- `test-jkt-015` **tolong telpon Mas Dimas sekarang**
  - gold: `{"contact": "Mas Dimas", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
  - extra slot — call_type: gold=None pred='voice'
- `test-jkt-016` **ujan gak ya ntar sore?**
  - gold: `{"intent": "get_weather"}`
  - output: `{"intent": "get_weather", "location": "jakarta", "time": "17:00"}`
  - extra slot — location: gold=None pred='jakarta'; time: gold=None pred='17:00'
- `test-jkt-025` **bangunin gue lusa jam 7 pagi**
  - gold: `{"date": "day_after_tomorrow", "intent": "set_alarm", "time": "07:00"}`
  - output: `{"intent": "set_alarm", "time": "07:00", "date": "lusa", "label": "lusa"}`
  - wrong slot value — date: gold='day_after_tomorrow' pred='lusa'; label: gold=None pred='lusa'

### malay (8)

- `test-msa-001` **Kejutkan saya pukul 6 pagi esok.**
  - gold: `{"date": "tomorrow", "intent": "set_alarm", "time": "06:00"}`
  - output: `{"intent": "set_alarm", "time": "06:30", "date": "tomorrow"}`
  - wrong slot value — time: gold='06:00' pred='06:30'
- `test-msa-002` **Set penggera pukul 5.45 pagi hari Isnin.**
  - gold: `{"date": "monday", "intent": "set_alarm", "time": "05:45"}`
  - output: `{"intent": "set_alarm", "time": "05:45", "date": "senin"}`
  - wrong slot value — date: gold='monday' pred='senin'
- `test-msa-004` **Tetapkan pemasa selama 20 minit.**
  - gold: `{"duration_seconds": 1200, "intent": "set_timer"}`
  - output: `{"intent": "set_timer", "duration_seconds": 120}`
  - wrong slot value — duration_seconds: gold=1200 pred=120
- `test-msa-007` **Ingatkan saya untuk ambil ubat pukul 8 malam.**
  - gold: `{"intent": "set_reminder", "task": "ambil ubat", "time": "20:00"}`
  - output: `{"intent": "set_reminder", "task": "ambil ubat", "time": "20:45"}`
  - wrong slot value — time: gold='20:00' pred='20:45'
- `test-msa-008` **Peringatkan saya hantar laporan kepada bos esok.**
  - gold: `{"date": "tomorrow", "intent": "set_reminder", "task": "hantar laporan kepada bos"}`
  - output: `{"intent": "set_reminder", "task": "hantar laporan kepada bos", "time": "00:00", "date": "tomorrow"}`
  - extra slot — time: gold=None pred='00:00'
- `test-msa-009` **Tolong ingatkan saya bayar bil air hari Jumaat pukul 3 petang.**
  - gold: `{"date": "friday", "intent": "set_reminder", "task": "bayar bil air", "time": "15:00"}`
  - output: `{"intent": "set_reminder", "task": "bayar bil air", "time": "15:30", "date": "jumaat"}`
  - wrong slot value — date: gold='friday' pred='jumaat'; time: gold='15:00' pred='15:30'
- `test-msa-016` **Bagaimana cuaca di Johor Bahru hari ini?**
  - gold: `{"date": "today", "intent": "get_weather", "location": "Johor Bahru"}`
  - output: `{"intent": "get_weather", "location": "Johor Bahru", "date": "hari ini"}`
  - wrong slot value — date: gold='today' pred='hari ini'
- `test-msa-022` **Bawa saya ke KLCC.**
  - gold: `{"destination": "KLCC", "intent": "navigate"}`
  - output: ``
  - invalid JSON — destination: gold='KLCC' pred=None

### code_switch (10)

- `test-cs-002` **tolong set alarm for 5.30 am dong**
  - gold: `{"intent": "set_alarm", "time": "05:30"}`
  - output: `{"intent": "set_alarm", "time": "05:30", "label": "5.30 am"}`
  - extra slot — label: gold=None pred='5.30 am'
- `test-cs-003` **wake me up jam 7 hari Sabtu ya**
  - gold: `{"date": "saturday", "intent": "set_alarm", "time": "07:00"}`
  - output: `{"intent": "set_alarm", "time": "07:00", "date": "sabtu"}`
  - wrong slot value — date: gold='saturday' pred='sabtu'
- `test-cs-004` **set timer 25 menit buat pomodoro**
  - gold: `{"duration_seconds": 1500, "intent": "set_timer", "label": "pomodoro"}`
  - output: `{"intent": "set_timer", "duration_seconds": 150, "label": "pomodoro"}`
  - wrong slot value — duration_seconds: gold=1500 pred=150
- `test-cs-007` **remind me buat submit assignment jam 11 malem**
  - gold: `{"intent": "set_reminder", "task": "submit assignment", "time": "23:00"}`
  - output: `{"intent": "set_reminder", "task": "submit assignment", "time": "23:45"}`
  - wrong slot value — time: gold='23:00' pred='23:45'
- `test-cs-008` **reminder dong, meeting sama client hari Rabu jam 2 siang**
  - gold: `{"date": "wednesday", "intent": "set_reminder", "task": "meeting sama client", "time": "14:00"}`
  - output: `{"intent": "set_reminder", "task": "meeting sama client hari Rabu jam 2 siang", "time": "14:00", "date": "hari rabu"}`
  - wrong slot value — date: gold='wednesday' pred='hari rabu'; task: gold='meeting sama client' pred='meeting sama client hari Rabu jam 2 siang'
- `test-cs-009` **jangan lupa ingetin gw call dentist tomorrow**
  - gold: `{"date": "tomorrow", "intent": "set_reminder", "task": "call dentist"}`
  - output: `{"intent": "set_reminder", "task": "call dentist", "time": "00:00", "date": "tomorrow"}`
  - extra slot — time: gold=None pred='00:00'
- `test-cs-012` **text my sister, tanya udah makan belum**
  - gold: `{"intent": "send_message", "message": "udah makan belum", "recipient": "sister"}`
  - output: `{"intent": "send_message", "recipient": "my sister", "message": "tanya udah makan belum"}`
  - wrong slot value — recipient: gold='sister' pred='my sister'
- `test-cs-013` **call mama sekarang dong**
  - gold: `{"contact": "mama", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "mama", "call_type": "voice"}`
  - extra slot — call_type: gold=None pred='voice'
- `test-cs-020` **play some lo-fi buat kerja**
  - gold: `{"intent": "play_music", "query": "lo-fi"}`
  - output: `{"intent": "play_music", "query": "lo-fi buat kerja"}`
  - wrong slot value — query: gold='lo-fi' pred='lo-fi buat kerja'
- `test-cs-025` **remind me to angkat jemuran in the afternoon**
  - gold: `{"intent": "set_reminder", "task": "angkat jemuran"}`
  - output: `{"intent": "set_reminder", "task": "angkat jemuran", "time": "15:00"}`
  - extra slot — time: gold=None pred='15:00'

