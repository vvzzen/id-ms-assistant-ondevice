# Error analysis: `apple_fm_guided.jsonl`

## Failure types by style (count of examples)

| Style | invalid JSON | wrong action | wrong slot value | missing slot | extra slot | all failures |
|---|---|---|---|---|---|---|
| formal_id | 3 | 0 | 5 | 2 | 0 | 10/25 |
| jakarta_slang | 1 | 3 | 7 | 0 | 3 | 14/25 |
| malay | 0 | 1 | 6 | 1 | 3 | 11/25 |
| code_switch | 0 | 2 | 5 | 0 | 4 | 11/25 |

## Action confusions (gold → predicted)

- send_message → set_alarm: 4
- send_message → set_reminder: 2

## Slot errors (when the action was right)

- duration_seconds (wrong): 9
- date (extra): 6
- call_type (extra): 6
- time (wrong): 5
- date (wrong): 4
- label (missing): 3
- label (wrong): 3
- contact (wrong): 3
- task (wrong): 2
- time (missing): 2
- app (missing): 2
- message (wrong): 1
- location (extra): 1
- label (extra): 1
- date (missing): 1
- time (extra): 1

## Versus `qwen3_merged_bf16.jsonl`

- fixed by fine-tuning: 2
- regressed: 39
- still failing in both: 7

### Regressions

- `test-fid-004` 'Atur pengatur waktu selama 15 menit.': `{"intent": "set_timer", "duration_seconds": 15}`
- `test-fid-005` 'Mohon pasang timer 2 jam untuk memanggang kue.': `{"intent": "set_timer", "duration_seconds": 120}`
- `test-fid-008` 'Tolong ingatkan saya menjemput anak di sekolah pukul 13.00.': ``
- `test-fid-009` 'Buat pengingat untuk rapat dengan klien pada hari Kamis pukul 9 pagi.': `{"intent": "set_reminder", "task": "rakit dengan klien", "date": "thursday"}`
- `test-fid-010` 'Kirim pesan WhatsApp ke Pak Hendra bahwa saya akan terlambat lima belas menit.': `{"intent": "send_message", "recipient": "Pak Hendra", "message": "saya akan terlambat lima belas menit"}`
- `test-fid-011` 'Tolong kirimkan SMS kepada Ibu: saya sudah sampai di bandara.': `{"intent": "send_message", "recipient": "Ibu", "message": "saya sudah sampai di bandara"}`
- `test-fid-012` 'Kirim pesan ke Dewi, katakan rapatnya ditunda sampai besok.': `{"intent": "send_message", "recipient": "Dewi", "message": "rakanya ditunda sampai besok"}`
- `test-fid-025` 'Setel timer sepuluh menit untuk merebus telur.': `{"intent": "set_timer", "duration_seconds": 540}`
- `test-jkt-004` 'timer 10 menit dong, gw lagi masak indomie': `{"intent": "set_timer", "duration_seconds": 300, "label": "gw lagi masak indomie"}`
- `test-jkt-005` 'itungin 30 detik ya': `{"intent": "set_timer", "duration_seconds": 300}`
- `test-jkt-007` 'ingetin gue beli galon ntar jam 4 sore': `{"intent": "set_reminder", "task": "beli galon", "time": "16:30", "date": "today"}`
- `test-jkt-008` 'ntar malem jam 9 ingetin gw transfer duit ke Andi': `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00", "date": "today"}`
- `test-jkt-010` 'chat si Rina bilangin gw udah otw': `{"intent": "set_reminder", "task": "gw udah otw"}`
- `test-jkt-011` 'wa nyokap gw dong, bilang gw pulang telat': `{"intent": "set_alarm", "time": "07:30", "label": "nyokap"}`
- `test-jkt-012` 'kirimin pesen ke Bang Jali, bang besok jadi futsal kagak?': `{"intent": "set_alarm", "time": "07:30", "label": "futsal"}`
- `test-jkt-013` 'telponin bokap gw dong': `{"intent": "make_call", "contact": "bapak", "call_type": "voice"}`
- `test-jkt-014` 'vidcall si Tasya bentar': `{"intent": "make_call", "contact": "Si Tasya", "call_type": "video"}`
- `test-jkt-015` 'tolong telpon Mas Dimas sekarang': `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
- `test-jkt-024` 'arahin ke rumah Bang Udin dong': ``
- `test-jkt-025` 'bangunin gue lusa jam 7 pagi': `{"intent": "set_alarm", "time": "07:00", "date": "tomorrow"}`
- `test-msa-002` 'Set penggera pukul 5.45 pagi hari Isnin.': `{"intent": "set_alarm", "time": "05:45", "date": "today"}`
- `test-msa-004` 'Tetapkan pemasa selama 20 minit.': `{"intent": "set_timer", "duration_seconds": 120}`
- `test-msa-005` 'Set pemasa 3 minit untuk rebus telur.': `{"intent": "set_timer", "duration_seconds": 180}`
- `test-msa-007` 'Ingatkan saya untuk ambil ubat pukul 8 malam.': `{"intent": "set_reminder", "task": "ambil ubat", "time": "20:00", "date": "today"}`
- `test-msa-009` 'Tolong ingatkan saya bayar bil air hari Jumaat pukul 3 petang.': `{"intent": "set_reminder", "task": "bayar bil air", "time": "15:30", "date": "friday"}`
- `test-msa-011` 'Hantar WhatsApp kepada abang saya: jumpa di kedai mamak pukul 9.': `{"intent": "set_alarm", "time": "09:00"}`
- `test-msa-013` 'Telefon mak saya.': `{"intent": "make_call", "contact": "mak", "call_type": "voice"}`
- `test-msa-015` 'Tolong hubungi Puan Rohana.': `{"intent": "make_call", "contact": "Puan Rohana", "call_type": "voice"}`
- `test-msa-018` 'Cuaca lusa macam mana?': `{"intent": "get_weather", "date": "tomorrow"}`
- `test-cs-002` 'tolong set alarm for 5.30 am dong': `{"intent": "set_alarm", "time": "05:30", "label": "pagi"}`
- `test-cs-003` 'wake me up jam 7 hari Sabtu ya': `{"intent": "set_alarm", "time": "07:30", "date": "today"}`
- `test-cs-004` 'set timer 25 menit buat pomodoro': `{"intent": "set_timer", "duration_seconds": 300, "label": "pomodoro"}`
- `test-cs-005` 'timer 1 jam please, lagi laundry': `{"intent": "set_timer", "duration_seconds": 300, "label": "lagi laundry"}`
- `test-cs-007` 'remind me buat submit assignment jam 11 malem': `{"intent": "set_reminder", "task": "submit assignment", "time": "23:00", "date": "today"}`
- `test-cs-008` 'reminder dong, meeting sama client hari Rabu jam 2 siang': `{"intent": "set_reminder", "task": "meeting sama client hari Rabu jam 2 siang"}`
- `test-cs-011` 'WA ke group kantor: guys meeting dipindah ke jam 3': `{"intent": "set_alarm", "time": "15:00", "label": "meeting"}`
- `test-cs-012` 'text my sister, tanya udah makan belum': `{"intent": "set_reminder", "task": "tanya udah makan belum"}`
- `test-cs-013` 'call mama sekarang dong': `{"intent": "make_call", "contact": "mama", "call_type": "voice"}`
- `test-cs-015` 'tolong call Pak RT': `{"intent": "make_call", "contact": "RT", "call_type": "voice"}`

## All failing examples

### formal_id (10)

- `test-fid-002` **Setel alarm jam 7 malam untuk minum obat.**
  - gold: `{"intent": "set_alarm", "label": "minum obat", "time": "19:00"}`
  - output: ``
  - invalid JSON — label: gold='minum obat' pred=None; time: gold='19:00' pred=None
- `test-fid-003` **Bangunkan saya pukul setengah enam pada hari Senin.**
  - gold: `{"date": "monday", "intent": "set_alarm", "time": "05:30"}`
  - output: ``
  - invalid JSON — date: gold='monday' pred=None; time: gold='05:30' pred=None
- `test-fid-004` **Atur pengatur waktu selama 15 menit.**
  - gold: `{"duration_seconds": 900, "intent": "set_timer"}`
  - output: `{"intent": "set_timer", "duration_seconds": 15}`
  - wrong slot value — duration_seconds: gold=900 pred=15
- `test-fid-005` **Mohon pasang timer 2 jam untuk memanggang kue.**
  - gold: `{"duration_seconds": 7200, "intent": "set_timer", "label": "memanggang kue"}`
  - output: `{"intent": "set_timer", "duration_seconds": 120}`
  - wrong slot value — duration_seconds: gold=7200 pred=120; label: gold='memanggang kue' pred=None
- `test-fid-008` **Tolong ingatkan saya menjemput anak di sekolah pukul 13.00.**
  - gold: `{"intent": "set_reminder", "task": "menjemput anak di sekolah", "time": "13:00"}`
  - output: ``
  - invalid JSON — task: gold='menjemput anak di sekolah' pred=None; time: gold='13:00' pred=None
- `test-fid-009` **Buat pengingat untuk rapat dengan klien pada hari Kamis pukul 9 pagi.**
  - gold: `{"date": "thursday", "intent": "set_reminder", "task": "rapat dengan klien", "time": "09:00"}`
  - output: `{"intent": "set_reminder", "task": "rakit dengan klien", "date": "thursday"}`
  - wrong slot value — task: gold='rapat dengan klien' pred='rakit dengan klien'; time: gold='09:00' pred=None
- `test-fid-010` **Kirim pesan WhatsApp ke Pak Hendra bahwa saya akan terlambat lima belas menit.**
  - gold: `{"app": "whatsapp", "intent": "send_message", "message": "saya akan terlambat lima belas menit", "recipient": "Pak Hendra"}`
  - output: `{"intent": "send_message", "recipient": "Pak Hendra", "message": "saya akan terlambat lima belas menit"}`
  - missing slot — app: gold='whatsapp' pred=None
- `test-fid-011` **Tolong kirimkan SMS kepada Ibu: saya sudah sampai di bandara.**
  - gold: `{"app": "sms", "intent": "send_message", "message": "saya sudah sampai di bandara", "recipient": "Ibu"}`
  - output: `{"intent": "send_message", "recipient": "Ibu", "message": "saya sudah sampai di bandara"}`
  - missing slot — app: gold='sms' pred=None
- `test-fid-012` **Kirim pesan ke Dewi, katakan rapatnya ditunda sampai besok.**
  - gold: `{"intent": "send_message", "message": "rapatnya ditunda sampai besok", "recipient": "Dewi"}`
  - output: `{"intent": "send_message", "recipient": "Dewi", "message": "rakanya ditunda sampai besok"}`
  - wrong slot value — message: gold='rapatnya ditunda sampai besok' pred='rakanya ditunda sampai besok'
- `test-fid-025` **Setel timer sepuluh menit untuk merebus telur.**
  - gold: `{"duration_seconds": 600, "intent": "set_timer", "label": "merebus telur"}`
  - output: `{"intent": "set_timer", "duration_seconds": 540}`
  - wrong slot value — duration_seconds: gold=600 pred=540; label: gold='merebus telur' pred=None

### jakarta_slang (14)

- `test-jkt-002` **alarm jam setengah 5 pagi dong, mau sahur**
  - gold: `{"intent": "set_alarm", "label": "sahur", "time": "04:30"}`
  - output: `{"intent": "set_alarm", "time": "07:30", "label": "sahur"}`
  - wrong slot value — time: gold='04:30' pred='07:30'
- `test-jkt-004` **timer 10 menit dong, gw lagi masak indomie**
  - gold: `{"duration_seconds": 600, "intent": "set_timer", "label": "masak indomie"}`
  - output: `{"intent": "set_timer", "duration_seconds": 300, "label": "gw lagi masak indomie"}`
  - wrong slot value — duration_seconds: gold=600 pred=300; label: gold='masak indomie' pred='gw lagi masak indomie'
- `test-jkt-005` **itungin 30 detik ya**
  - gold: `{"duration_seconds": 30, "intent": "set_timer"}`
  - output: `{"intent": "set_timer", "duration_seconds": 300}`
  - wrong slot value — duration_seconds: gold=30 pred=300
- `test-jkt-007` **ingetin gue beli galon ntar jam 4 sore**
  - gold: `{"intent": "set_reminder", "task": "beli galon", "time": "16:00"}`
  - output: `{"intent": "set_reminder", "task": "beli galon", "time": "16:30", "date": "today"}`
  - wrong slot value — time: gold='16:00' pred='16:30'; date: gold=None pred='today'
- `test-jkt-008` **ntar malem jam 9 ingetin gw transfer duit ke Andi**
  - gold: `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00"}`
  - output: `{"intent": "set_reminder", "task": "transfer duit ke Andi", "time": "21:00", "date": "today"}`
  - extra slot — date: gold=None pred='today'
- `test-jkt-010` **chat si Rina bilangin gw udah otw**
  - gold: `{"intent": "send_message", "message": "gw udah otw", "recipient": "Rina"}`
  - output: `{"intent": "set_reminder", "task": "gw udah otw"}`
  - wrong action — message: gold='gw udah otw' pred=None; recipient: gold='Rina' pred=None
- `test-jkt-011` **wa nyokap gw dong, bilang gw pulang telat**
  - gold: `{"app": "whatsapp", "intent": "send_message", "message": "gw pulang telat", "recipient": "nyokap"}`
  - output: `{"intent": "set_alarm", "time": "07:30", "label": "nyokap"}`
  - wrong action — app: gold='whatsapp' pred=None; message: gold='gw pulang telat' pred=None; recipient: gold='nyokap' pred=None
- `test-jkt-012` **kirimin pesen ke Bang Jali, bang besok jadi futsal kagak?**
  - gold: `{"intent": "send_message", "message": "bang besok jadi futsal kagak?", "recipient": "Bang Jali"}`
  - output: `{"intent": "set_alarm", "time": "07:30", "label": "futsal"}`
  - wrong action — message: gold='bang besok jadi futsal kagak?' pred=None; recipient: gold='Bang Jali' pred=None
- `test-jkt-013` **telponin bokap gw dong**
  - gold: `{"contact": "bokap", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "bapak", "call_type": "voice"}`
  - wrong slot value — contact: gold='bokap' pred='bapak'; call_type: gold=None pred='voice'
- `test-jkt-014` **vidcall si Tasya bentar**
  - gold: `{"call_type": "video", "contact": "Tasya", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "Si Tasya", "call_type": "video"}`
  - wrong slot value — contact: gold='Tasya' pred='Si Tasya'
- `test-jkt-015` **tolong telpon Mas Dimas sekarang**
  - gold: `{"contact": "Mas Dimas", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "Mas Dimas", "call_type": "voice"}`
  - extra slot — call_type: gold=None pred='voice'
- `test-jkt-016` **ujan gak ya ntar sore?**
  - gold: `{"intent": "get_weather"}`
  - output: `{"intent": "get_weather", "location": "jakarta", "date": "today"}`
  - extra slot — location: gold=None pred='jakarta'; date: gold=None pred='today'
- `test-jkt-024` **arahin ke rumah Bang Udin dong**
  - gold: `{"destination": "rumah Bang Udin", "intent": "navigate"}`
  - output: ``
  - invalid JSON — destination: gold='rumah Bang Udin' pred=None
- `test-jkt-025` **bangunin gue lusa jam 7 pagi**
  - gold: `{"date": "day_after_tomorrow", "intent": "set_alarm", "time": "07:00"}`
  - output: `{"intent": "set_alarm", "time": "07:00", "date": "tomorrow"}`
  - wrong slot value — date: gold='day_after_tomorrow' pred='tomorrow'

### malay (11)

- `test-msa-002` **Set penggera pukul 5.45 pagi hari Isnin.**
  - gold: `{"date": "monday", "intent": "set_alarm", "time": "05:45"}`
  - output: `{"intent": "set_alarm", "time": "05:45", "date": "today"}`
  - wrong slot value — date: gold='monday' pred='today'
- `test-msa-003` **Tolong pasang jam loceng pukul 10 malam untuk tidur.**
  - gold: `{"intent": "set_alarm", "label": "tidur", "time": "22:00"}`
  - output: `{"intent": "set_alarm", "time": "22:30", "label": "untuk tidur"}`
  - wrong slot value — label: gold='tidur' pred='untuk tidur'; time: gold='22:00' pred='22:30'
- `test-msa-004` **Tetapkan pemasa selama 20 minit.**
  - gold: `{"duration_seconds": 1200, "intent": "set_timer"}`
  - output: `{"intent": "set_timer", "duration_seconds": 120}`
  - wrong slot value — duration_seconds: gold=1200 pred=120
- `test-msa-005` **Set pemasa 3 minit untuk rebus telur.**
  - gold: `{"duration_seconds": 180, "intent": "set_timer", "label": "rebus telur"}`
  - output: `{"intent": "set_timer", "duration_seconds": 180}`
  - missing slot — label: gold='rebus telur' pred=None
- `test-msa-006` **Pasang pemasa satu jam setengah.**
  - gold: `{"duration_seconds": 5400, "intent": "set_timer"}`
  - output: `{"intent": "set_timer", "duration_seconds": 300}`
  - wrong slot value — duration_seconds: gold=5400 pred=300
- `test-msa-007` **Ingatkan saya untuk ambil ubat pukul 8 malam.**
  - gold: `{"intent": "set_reminder", "task": "ambil ubat", "time": "20:00"}`
  - output: `{"intent": "set_reminder", "task": "ambil ubat", "time": "20:00", "date": "today"}`
  - extra slot — date: gold=None pred='today'
- `test-msa-009` **Tolong ingatkan saya bayar bil air hari Jumaat pukul 3 petang.**
  - gold: `{"date": "friday", "intent": "set_reminder", "task": "bayar bil air", "time": "15:00"}`
  - output: `{"intent": "set_reminder", "task": "bayar bil air", "time": "15:30", "date": "friday"}`
  - wrong slot value — time: gold='15:00' pred='15:30'
- `test-msa-011` **Hantar WhatsApp kepada abang saya: jumpa di kedai mamak pukul 9.**
  - gold: `{"app": "whatsapp", "intent": "send_message", "message": "jumpa di kedai mamak pukul 9", "recipient": "abang"}`
  - output: `{"intent": "set_alarm", "time": "09:00"}`
  - wrong action — app: gold='whatsapp' pred=None; message: gold='jumpa di kedai mamak pukul 9' pred=None; recipient: gold='abang' pred=None
- `test-msa-013` **Telefon mak saya.**
  - gold: `{"contact": "mak", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "mak", "call_type": "voice"}`
  - extra slot — call_type: gold=None pred='voice'
- `test-msa-015` **Tolong hubungi Puan Rohana.**
  - gold: `{"contact": "Puan Rohana", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "Puan Rohana", "call_type": "voice"}`
  - extra slot — call_type: gold=None pred='voice'
- `test-msa-018` **Cuaca lusa macam mana?**
  - gold: `{"date": "day_after_tomorrow", "intent": "get_weather"}`
  - output: `{"intent": "get_weather", "date": "tomorrow"}`
  - wrong slot value — date: gold='day_after_tomorrow' pred='tomorrow'

### code_switch (11)

- `test-cs-002` **tolong set alarm for 5.30 am dong**
  - gold: `{"intent": "set_alarm", "time": "05:30"}`
  - output: `{"intent": "set_alarm", "time": "05:30", "label": "pagi"}`
  - extra slot — label: gold=None pred='pagi'
- `test-cs-003` **wake me up jam 7 hari Sabtu ya**
  - gold: `{"date": "saturday", "intent": "set_alarm", "time": "07:00"}`
  - output: `{"intent": "set_alarm", "time": "07:30", "date": "today"}`
  - wrong slot value — date: gold='saturday' pred='today'; time: gold='07:00' pred='07:30'
- `test-cs-004` **set timer 25 menit buat pomodoro**
  - gold: `{"duration_seconds": 1500, "intent": "set_timer", "label": "pomodoro"}`
  - output: `{"intent": "set_timer", "duration_seconds": 300, "label": "pomodoro"}`
  - wrong slot value — duration_seconds: gold=1500 pred=300
- `test-cs-005` **timer 1 jam please, lagi laundry**
  - gold: `{"duration_seconds": 3600, "intent": "set_timer", "label": "laundry"}`
  - output: `{"intent": "set_timer", "duration_seconds": 300, "label": "lagi laundry"}`
  - wrong slot value — duration_seconds: gold=3600 pred=300; label: gold='laundry' pred='lagi laundry'
- `test-cs-007` **remind me buat submit assignment jam 11 malem**
  - gold: `{"intent": "set_reminder", "task": "submit assignment", "time": "23:00"}`
  - output: `{"intent": "set_reminder", "task": "submit assignment", "time": "23:00", "date": "today"}`
  - extra slot — date: gold=None pred='today'
- `test-cs-008` **reminder dong, meeting sama client hari Rabu jam 2 siang**
  - gold: `{"date": "wednesday", "intent": "set_reminder", "task": "meeting sama client", "time": "14:00"}`
  - output: `{"intent": "set_reminder", "task": "meeting sama client hari Rabu jam 2 siang"}`
  - wrong slot value — date: gold='wednesday' pred=None; task: gold='meeting sama client' pred='meeting sama client hari Rabu jam 2 siang'; time: gold='14:00' pred=None
- `test-cs-011` **WA ke group kantor: guys meeting dipindah ke jam 3**
  - gold: `{"app": "whatsapp", "intent": "send_message", "message": "guys meeting dipindah ke jam 3", "recipient": "group kantor"}`
  - output: `{"intent": "set_alarm", "time": "15:00", "label": "meeting"}`
  - wrong action — app: gold='whatsapp' pred=None; message: gold='guys meeting dipindah ke jam 3' pred=None; recipient: gold='group kantor' pred=None
- `test-cs-012` **text my sister, tanya udah makan belum**
  - gold: `{"intent": "send_message", "message": "udah makan belum", "recipient": "sister"}`
  - output: `{"intent": "set_reminder", "task": "tanya udah makan belum"}`
  - wrong action — message: gold='udah makan belum' pred=None; recipient: gold='sister' pred=None
- `test-cs-013` **call mama sekarang dong**
  - gold: `{"contact": "mama", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "mama", "call_type": "voice"}`
  - extra slot — call_type: gold=None pred='voice'
- `test-cs-015` **tolong call Pak RT**
  - gold: `{"contact": "Pak RT", "intent": "make_call"}`
  - output: `{"intent": "make_call", "contact": "RT", "call_type": "voice"}`
  - wrong slot value — contact: gold='Pak RT' pred='RT'; call_type: gold=None pred='voice'
- `test-cs-025` **remind me to angkat jemuran in the afternoon**
  - gold: `{"intent": "set_reminder", "task": "angkat jemuran"}`
  - output: `{"intent": "set_reminder", "task": "angkat jemuran", "time": "14:00", "date": "saturday"}`
  - extra slot — time: gold=None pred='14:00'; date: gold=None pred='saturday'

