# J.A.R.V.I.S. — Holographic Desktop AI Assistant

A single-file Python desktop assistant with an animated holographic HUD,
microphone voice input, speech recognition, text-to-speech, system monitoring,
real computer commands, free knowledge lookups, and an optional AI backend.
It can also answer silently on screen only, look at pictures you paste from
the clipboard, and hand itself to other people as separate PIN-managed
profiles (section 7.6).

**Current build: `MK_85_FINAL-30`** — *"I want to change my jarvis apikey and use this one. Use different models for different things … the best models from grosq"*
The brain is on the owner's **Groq** key now, and it is no longer one model doing every job: a short spoken line starts on
`openai/gpt-oss-20b` (measured ~0.2 s), an ordinary conversation on `qwen/qwen3.8-27b` (~0.2 s, no hidden reasoning tokens), and a
long, code-shaped or explicitly reasoning ask on `openai/gpt-oss-120b` (the only one allowed to think, ~2 s), with the other two
still in the cascade when one is busy. Whisper `whisper-large-v3-turbo` is the ears (~0.6 s on a real spoken WAV). The same free
key stays universal — it is in the program, in `DEFAULT_CONFIG`, in every shipped `config.json` and in every JARN account — and a
config still carrying the retired Gemini key is moved across, endpoint and model included, in one pass. Details in §7.60.

**`MK_85_FINAL-29`** — *"The moment i say something like ram, voice, specs it instantly triggers the hologram."*
He was not asking, he was talking. A sentence that merely mentioned a part was being read as a request: "Do you like the new
voice i gave you?" was answered *"Listening is switched off, so nothing is turned into words."*, "i was reading about ram" was
answered with his own memory usage, and "how much ram does the new phone have" lit the RAM hologram. The readout branch now
needs positive evidence that the sentence is addressed at **this** machine: a bare part name (`ram`, `cpu usage`, `my battery`),
a question that points at his own box (`what's my ram usage`, `is my gpu hot`), or an order (`check my ram`, `show me the linux
hologram`). A definition question ("what is ram") is deliberately not one of those, and a sentence about JARVIS himself ("your
voice") is conversation. Everything else reaches the online brain, which is what can actually answer it. Details in §7.59.

**`MK_85_FINAL-28`** — the voice is Fish Audio's cloud TTS now, not a
local Piper model, and the whole Piper payload (about 206 MB of `piper.exe`, DLLs and
`.onnx` voices) is out of both artifacts. The FINAL-28 notes below have the detail; the short version is
that `client.tts.convert()` renders each chunk with the owner's reference voice
(`612b878b113047d9a770c069c8b4fdfe`, model `s2.1-pro-free`), the returned WAV is repaired
(`wav_fix_sizes`) and played through the same interruptible path as before, so barge-in,
the loudness scope and the RENDER/WAIT counters are unchanged. Markdown is stripped before
he speaks. Greek skips the English reference voice and goes to edge-tts `el-GR`. The chain
is `fish → edge → pyttsx3 → espeak → sapi`, so a machine with no network still talks.

`MK_85_FINAL-1` — a patch under his own ship name, and it answers four asks, the first three in one sentence:
*"I tried the exe and it worked but it kept popping out command linus on top of jarvis. Fix that as it is a very unpleasant
user expeirience. … Make a new folder on the project called "RELEASES". That is where you put them. Give him a futuristic app
icon that fits him well"* (§7.56), and then *"I tried installing the .deb file on MX linux and via discover it wouldnt load and
via gdebi package installer it said could not open jarvis.deb the package might be corruptedd … On command line it said file
unsupported"* (§7.56). The black windows were not a bug in one place: a `--windowed` exe has no console of its own,
so Windows handed **every** helper program a fresh one — `piper.exe` for each sentence of voice, PowerShell for a temperature
and for a clipboard read, `nvidia-smi`, `arecord`, `cmd.exe`, a launched program, the Chrome worker. Twenty-three sites started
a child and five of them said anything about a window. There is now one rule instead: **nothing calls `subprocess` directly**.
Everything goes through `_sub_run` / `_sub_popen` / `_sub_call`, which set `CREATE_NO_WINDOW` unless the call site names its own
flag — which is why Chrome still gets `DETACHED_PROCESS`, the one flag that must differ. A hidden helper is still a helper: the
suite starts real ones through the wrappers and reads back their answer and exit code, a syntax-tree walk of the shipped file
**fails the build** if a raw call comes back, and ⚙ SETTINGS says which rule is in force, names the helper it last ran with the
flag it was given, and carries a **Test: run a helper hidden** button. The finished files now build into **`RELEASES/`**, and
nothing writes to `dist/` any more. The icon is not a stock picture: `_mk85f1_gen_icon.py` draws the panel's own reactor at rest
— the ball of light, from the geometry `jarvis.py` already uses, in his inks — and writes `jarvis.ico` (16/24/32/48/64 as
bitmaps, 128 and 256 as PNG) plus `jarvis_icon.png`. `--icon` puts the `.ico` on the **file**; a copy of both rides **inside**
the exe, and the running panel hands them to Tk, so the taskbar button and Alt-Tab wear the same light instead of Tk's feather,
and the `.deb` installs the same picture as its menu icon. The boot log and SETTINGS carry an **icon** line naming which files
were found and whether they reached the window. The fourth ask was the package itself, and it was never corrupted: the two
bodies inside the `.deb` were **zstd**, which `dpkg -i` reads and **apt does not** — and Discover, GDebi and the MX Package
Installer all go through apt. `make_deb.py` now builds `-Zxz --uniform-compression` and then reads the finished file's own
`ar` members back, refusing to hand over a package an older apt cannot open. `hud_calm_fps` is still **12**, and the panel
did not change by one pixel.

`MK_85_FINAL` is the build that closes the MK 85 generation, and it answers a request with two file names in it:
*"Now prepeare for a big one… Keep the current jarvis files of course but also create a new JARVIS-MK_ 85.exe. Thats right!
Make jarvis an exe file and also make a jarvis.deb file so that he can be installed on linux"* (§7.55). Nothing about the panel
changed; what changed is that the same 30,000 lines now start **three** ways, and every file in him is resolved against one of
**three folders** instead of one — `APP_DIR` (where the running file sits), `RES_DIR` (what travels *inside* the program: the
368 pictures, the 23 models, both voices and their phoneme table, the hand model, the shipped `config.json`) and `DATA_DIR`
(what he writes back: `config.json`, memory, timers, the admin file, the Chrome profile, the launch log). Because a one-file
build unpacks its art into a temp folder that is **deleted on exit**, and a `.deb` installs into `/usr/share/jarvis`, which
root owns, "the folder I was started in" was a promise neither shape could keep. `DATA_DIR` follows it while the folder really
takes writes — tested by creating and deleting a probe file, not by reading permission bits — and otherwise becomes
`~/.local/share/JARVIS` (or `LOCALAPPDATA`), seeded on first start from the copy that shipped with him and explained in the log:
`(I cannot write in my own folder, so my settings live here instead)`. Then Linux became a platform rather than a refusal:
the readouts ask `/proc` and `/sys`, the microphone records through `arecord`, sound plays through `pw-play`/`paplay`/`aplay`,
the pointer warps and clicks through libX11 + libXtst, the screen is captured by whatever the desktop ships, Chrome is driven
over CDP with Linux paths, hand tracking ships **off** and says why, and **eSpeak is the fifth rung** of the voice chain
(`piper → edge-tts → pyttsx3 → espeak → sapi`) because that platform has no built-in voice to fall back on. Measured, not
assumed: `RELEASES/JARVIS-MK_85.exe` is **196.3 MB** as `MK_85_FINAL` built it and
**196.5 MB** as `MK_85_FINAL-1` rebuilds it — the payload gained the two icon files — and the five starts its own probe measured
break that wait into
**13.8 / 15.0 / 15.7 / 16.4 / 24 s** of unpacking before a line of JARVIS runs plus **0.8–4.0 s** once it does — and
`RELEASES/jarvis.deb` was **Version 85.final**, 188 MB installed, packed
in WSL with `dpkg-deb` without ever running `apt` or touching a system folder. `python make_exe.py --probe` and
`python make_deb.py` are how both are rebuilt.
The patch before it, `MK 85-2`, answered a one-word report:
*"Wtf"*, attached to a screenshot in which JARVIS read a Greek search title out loud as if it were the
language he had been spoken in, and then answered the complaint about it with *"Listening is switched
off, so nothing is turned into words"* — his microphone status, which nobody had asked about (§7.54).
Three defects and one dead end: quoted matter now has no vote on the reply language (the decision is
made on the sentence's **carrier**, everything outside `"…"`, `“…”`, `«…»`, and deliberately **not**
outside single quotes, because Greek school forms write `Α' Γυμνασίου`); a hardware readout no longer
answers an **order** (`\bvoice\b` is the microphone readout's trigger word and the complaint merely
contained it — the fourth entry in this file's substring family after ho-LOG-ram, `scrollTop` and
`\bos\b`); and because the barge watcher is the only thing in the program that ever calls
`tts.interrupt()`, and it stands down while `voice_input.enabled` is False, a muted JARVIS could not be
cut off by ANY means. So Greek has a real voice now — a second Piper model, auto-detected from any
`el_GR` file in the folder, chosen by the answer's own letters, with a SETTINGS menu, a status line that
names the file it loaded, and a button that renders eleven Greek words and plays them — and
**Ctrl+Shift+Q** stops him from the keyboard on every engine, muted or not, with the deck's BARGE lamp
saying which of `off / mute / local / no mic / on` is the reason it would not hear you.
The patch before it, `MK 85-1`, answered *"Talking over doesnt work it just makes him repeat what he
said"* (§7.53): MK 85 purged `winsound` mid-word in order to measure the room, `winsound` keeps no
playback position, so a clip stopped to listen could only be **re-sent whole** — every listen cost a
sentence said twice — and the watcher judged "be suspicious" on a 3-window tail while "cut him off"
demanded 16, so a rise big enough to interrupt was always grabbed by the ask first. Now the listening
stands in the **gap between sentences** (`_listen_gap` + `ask_listen/listening/answer_listen`), nothing is
ever purged to find out who was loud, and the evidence is a **duty cycle** over his own live echo instead
of an unbroken streak no person talking can hold. A shout cuts him in **0.8 s without a breath being
asked for**.
The base it patches, `MK 85`, is a new base number, approved by him, for the generation that rebuilt the panel and then
fixed the two things that made it feel broken (§7.52). His words were *"make the whole panel look like the movie"*, and
then, three screenshots later, *"3 times in a row… Also please make his voice sound more natural. The voice is alright but
the flow of it is dookie. More importantly though fix the api"*. So that build is four stages of look plus two measured
repairs:
* **The panel** is a mission screen now, not a log with a ball on it: the loading sequence from the video, a multi-layer
arc reactor as the new default (`reactor_style: arc` — six concentric segmented rings turning against each other, tick
rings, a scan head, energy pulses, particle bands, beams and a filling progress arc, with the three earlier cores kept as
options), and **four regions** laid out off one floor — LEFT telemetry with live graphs, TOP identification and link bar,
BOTTOM the voice scope and command deck, RIGHT the transcript and operation column.
* **The waveform is his own voice.** While he talks the deck plots the loudness windows read off the WAV files Piper just
rendered (`MY VOICE ▸ PIPER · N W`), not the room's microphone, and when he stops the microphone takes over — naming which
of its reasons it is.
* **The speech pipeline is on the screen**: the operation column reads top-down as *heard → recognising → answered*, and the
bottom deck's right plate says which leg is holding your sentence, so *"he ignored me"* and *"he never heard me at all"* are
two different sentences instead of the same silence.
* **Barge-in** — *"if i speak while he is speaking he stops talking"*. The microphone is watched while he talks, in two
passes, because a mic next to a loudspeaker hears him too: his own voice through the mic sets the gate (`barge_gain`, 1.7),
then a quarter-second of real silence decides. There is a self-test button in ⚙ SETTINGS that says which pass it reached.
*(This is the design; MK 85's **arbiter** was not it — it stopped a sentence to buy that silence and then said the sentence
again, and its streak test could not be met by anybody actually talking. §7.53 is the repair, and it is what ships.)*
* **The brain.** `JARVIS: gemini-3.6-flash did not answer (timeout, 15.1s)` three asks in a row was **not** the models'
fault and **not** his key. `ai_timeout 15` sat *under* what the endpoint takes, and `ai_deadline 30` funded exactly two dead
hops, so the whole wait budget was spent before a model that answers was asked. Re-measured against his live key in three
passes: the ceilings are **12 s / 40 s / 4 models**, `GEMINI_CHAT_MODELS` is the four names that reply today
(`gemini-3-flash-preview` 1.0–2.1 s every call, `3.1-flash-lite` 0.6–2.4 s, `3.5-flash` 2.6–3.9 s, `3.6-flash`), the two
alias names he was configured for are 503-or-hang magnets and are now migrated away from, the thinking dial is **`minimal`**
instead of `low` (**0** hidden tokens, measured against 260), and a config that never named a brain model no longer starts
its cascade on the speech-to-text alias — that one took 14–20 s per answer. Live after the change: **2.10 s, 1.23 s,
1.05 s, one hop, whole answers.**
* **`config.json` now upgrades itself, out loud.** A saved value beats a default, which is right for a preference and wrong
for a number this file once shipped *as* its own default. The superseded pairs live in `STALE_DEFAULTS` /
`STALE_BRAIN_MODELS`; `load_config()` moves them, writes the file back, and the boot log prints one SYSTEM line per value
(`config.json carried an old default, so I updated it: ai_timeout 15s -> 12s…`), and the CONFIG stage says how many moved.
A number you set yourself is never touched — the upgrade fires on the exact old value only.
* **The voice flow.** Not the timbre — the shape. Every `piper.exe` call pays ~1.2 s reloading its ONNX model, so one call
per sentence spent six reloads on six sentences, and a short first clip could not cover the next render: a hole of dead air
mid-answer (measured **+0.47 s**), plus a **0.48 s** tail of silence on every clip. An answer is now rendered in **chunks of
up to three sentences / 42 words**, a first sentence too short to cover a load rides with the next one, `voice_speed` finally
reaches this backend (as `--length_scale`, clamped to the measured 0.90–1.10 band), and `piper_sentence_silence` came down
to **0.24**. Measured on his own voice and his own clips: **6 calls → 3**, first sound at **1.23 s**, the tightest render
**3.50 s** of slack ahead of the audio that needs it, internal gaps **0.47–0.51 s → 0.35–0.41 s**, tail **0.47 → 0.37 s**.
The panel's `OUT` line carries `· N RENDER(S) · M WAIT(S)`, so a stall is a number and not an impression.

The build before it, `MK 42-20`, was the screenshot that said nothing and his own log that did (§7.51):
`Click the first result from the official zorin os` came back as `You are running Windows 11 build 26200.` while the page
sat still — the word `os` inside the NAME of the site he pointed at was the switch that opens his operating-system readout,
and the page router sat BELOW the hardware readouts. `_page_request()` is section **7b** now, routed before anything that
reads a sensor, and `_LOOK_ELSEWHERE` makes a machine readout step aside when the sentence says search, browse, click,
download, install, scroll, visit, site, page, result or video — matched as **whole words**, which is what keeps `os` and
"what os is installed" reading his own machine (the third occurrence of the `in text` substring trap, after ho-LOG-ram and
`scrollTop`). `MK 42-19` made him **work the page** he is showing you instead of a picture of it (§7.50), `MK 42-18` fixed
his three complaints about being cut off, the OS hologram and the pale panel (§7.49), `MK 42-17` stopped the `JARVIS / CORE`
letters flashing and made a hologram finally draggable (§7.48), `MK 42-16` ended the launch freeze (§7.47), and `MK 42-15`
made the holograms real 3D models plus 23 `.glb` assets (§7.46).
The boot line now prints **"MK 85 fully operational. Starting systems..."** — `BOOT_BASE_MK` strips a `-N` patch suffix, so
a base build prints its own number again — and the first SYSTEM line names the exact stamp,
`JARVIS core initializing... (build MK 85-1)`.
The numbering and the mapping from the older `MK 43`…`MK 49` stamps are in §7.29 and §7.42.

## 1. Python version

Install **Python 3.11 or 3.12 (64-bit)** from https://www.python.org/downloads/
and check "Add python.exe to PATH" during installation.
(Python 3.13/3.14 also run the app, but PyAudio may not have prebuilt wheels
for them yet, which would disable the microphone.)

## 2. Install packages

Open a terminal (cmd / PowerShell) **in this folder** and run:

```
pip install -r requirements.txt
```

or one by one:

```
pip install pyttsx3 SpeechRecognition PyAudio psutil edge-tts playsound
```

- `pyttsx3` — offline text-to-speech (Windows SAPI5 voices)
- `SpeechRecognition` + `PyAudio` — microphone speech-to-text
- `psutil` — CPU / RAM / battery stats
- `edge-tts` — **optional, recommended**: natural neural male voice (needs internet)
- `playsound` — **optional**: mp3 playback for the neural voice
- `mediapipe` + `opencv-python` + `numpy` — **optional**: hand tracking only
  (section 7.12). Heavy wheels, not in `requirements.txt` on purpose.
- `websocket-client` — **optional**: browser control only (section 7.13)

Everything is optional except for a better experience: with **zero** packages
installed, JARVIS still speaks (Windows built-in System.Speech), still runs the
HUD, and still executes every built-in command via the text bar.

### IMPORTANT for Thonny users

Thonny can run with its **own bundled Python**, which does NOT see packages you
installed with system `pip`. If the log shows `No module named 'pyttsx3'`:

1. In Thonny look at the bottom-right interpreter selector.
2. Either switch it to your system Python 3.11/3.12
   (**Tools → Options → Interpreter → "Same interpreter which runs Thonny"
   OFF / select the installed python.exe**),
3. or install the packages **inside Thonny**: **Tools → Manage packages →
   install pyttsx3, SpeechRecognition, PyAudio, psutil, edge-tts, playsound**.

On first boot JARVIS prints the exact interpreter path it is using and the
exact pip command for anything missing — copy/paste that command.

## 3. Run it

1. Open Thonny → **File → Open** → `jarvis.py` → press **Run (F5)**.
   (Or in a terminal: `python jarvis.py`)
2. The HUD opens borderless and fullscreen. **F11** or the ⛶ button toggles
   windowed mode, **—** minimises (it shrinks the moving reactor into a corner of
   the panel — nothing closes, and pressing it again brings the big circle back),
   **✕** or **Esc** exits.
3. Type commands in the bottom bar, or speak them ("Jarvis, what time is it?").

Want to run him on someone else's PC (or from a USB stick)? Use the
self-contained `JARVISBUND\` folder — see section 7.9.

## 4. Voice (how JARVIS speaks)

JARVIS picks the best available speech engine automatically, in this order:

| Priority | Engine | Quality | Needs |
|---|---|---|---|
| 1 | **Fish Audio** cloud TTS via `fish-audio-sdk` | the owner's reference voice, natural | internet + `pip install "fish-audio-sdk[utils]"` |
| 2 | `edge-tts` neural voice `en-GB-RyanNeural` | natural, calm male, JARVIS-like | internet + `pip install edge-tts` |
| 3 | `pyttsx3` (SAPI5, prefers Microsoft David) | good, offline | `pip install pyttsx3` |
| 4 | `espeak-ng` (Linux) / Windows System.Speech | robotic, offline | `apt install espeak-ng` / nothing on Windows |

Each sentence falls through the chain if an engine fails, so losing internet
mid-session silently drops to offline voices. The voice lives in
`config.json`: `"fish_api_key"` (or the `FISH_API_KEY` environment variable),
`"fish_reference_id"` (the voice to clone) and `"fish_model"`
(`s2.1-pro-free` by default); `"fish_timeout"` bounds one chunk. The key, the
reference and the model are also compiled into `jarvis.py`, so an empty config
is repaired on load and a friend's copy speaks without pasting anything.
Change the edge-tts neural voice via `"edge_voice"` (e.g. `en-US-GuyNeural`,
`en-US-ChristopherNeural`, `en-GB-RyanNeural`) and the Greek voice via
`"edge_voice_el"`. Change offline voice via
`preferred_voice_keywords`, speed via `tts_rate` / `sapi_rate` / `voice_speed`.

> Greek answers never go to the English reference voice: they are spoken by
> edge-tts `el-GR` (`edge_voice_el`, default `el-GR-NervosNeural`), and
> SETTINGS > MY VOICE says which voice that is. With no edge-tts installed the
> Greek line names the engine that would speak it instead.

> Markdown is written for the eye, so `**bold**`, `# headings` and `* bullets`
> are stripped before the text reaches any engine — he reads the words, not the
> punctuation.

## 5. Microphone / voice input

JARVIS picks the best available microphone backend automatically:

| Priority | Backend | Needs | Accuracy |
|---|---|---|---|
| 1 | **Cloud STT** — zero-dependency `waveIn` capture + Gemini/Groq/OpenAI transcription API | a free API key + internet | **Best** |
| 2 | `SpeechRecognition` + `PyAudio` + Google web STT | those pip packages + internet | Good |
| 3 | **Windows built-in OFFLINE dictation** (`System.Speech.Recognition`, hidden PowerShell) | **nothing — zero pip packages, no internet** | Weak |

So even on a bare Python install the microphone works: the log will show
`Microphone online via Windows offline dictation`. Every backend pauses while
JARVIS speaks so it never hears itself.

### Recommended: turn on cloud STT (fixes "it mishears me")

The built-in offline dictation is the reason "Jarvis" comes back as a random
word — Windows' local recognizer is just weak. A **cloud** recognizer is
dramatically more accurate and needs **no pip packages** (JARVIS records with
the Windows `waveIn` API directly). Two free options, and since FINAL-30 the
first one needs no setup at all: the shipped universal Groq key is already in
the program, so a fresh install transcribes before any `config.json` exists.

**Option A — Groq Whisper (the shipped default, free and very fast):**
1. It already works: `stt_provider` ships as `"groq"`, the endpoint is
   `https://api.groq.com/openai/v1`, and `stt_model` is
   `whisper-large-v3-turbo`. The universal key is inside the program and in
   every shipped `config.json`.
2. To use a key of your own instead, go to **https://console.groq.com** →
   sign in → **API Keys** → **Create API Key**, copy it (starts with `gsk_`),
   and set `"stt_api_key": "gsk_your_key_here"`. A key you paste always wins.
3. Restart. The log shows `cloud Whisper STT (whisper-large-v3-turbo via api.groq.com)`.

**Option B — Gemini (one Google login, no card):**
1. Go to **https://aistudio.google.com/api-keys**, sign in with Google,
   click **Create API key**, and copy it (starts with `AIza`).
2. Open `config.json` and set:
   ```json
   "stt_provider": "gemini",
   "stt_api_key": "AIza_your_key_here",
   ```
   Or, safer, use an environment variable (PowerShell):
   `setx GEMINI_API_KEY "AIza_your_key_here"` then restart Thonny — with
   `stt_provider` set to `"gemini"` (or left `"auto"`, which auto-detects
   `GEMINI_API_KEY`).
3. Restart JARVIS. The boot log shows `Microphone online via cloud Gemini STT`.

> **One key powers everything:** the universal key is a Groq key and it is
> reused for the **AI brain** too, so you get open-ended conversation as well
> as speech recognition with no second paste. A Gemini key you paste into
> `stt_api_key` (or put in `GEMINI_API_KEY`) is reused the same way and talks
> to Google's native Gemini endpoint. Pasting a key the other way round is
> safe: the key's own shape (`gsk_…` or `AIza…`/`AQ.…`) decides the provider,
> because a valid key sent to the wrong endpoint answers 401 on every sentence
> and looks exactly like a broken microphone.
>
> Gemini's free tier occasionally answers **503 (overloaded)**. JARVIS retries
> once and then hops to a backup Gemini model so your sentence is not lost;
> if it keeps happening, wait a minute or change `stt_gemini_model`.

Then just talk — say **"Jarvis, what time is it"**, pause, and it transcribes
correctly. Relevant `config.json` keys:

| Key | Default | Meaning |
|---|---|---|
| `stt_provider` | `groq` | `groq`/`openai`, `gemini`, `auto`, or `none` (disable) |
| `stt_api_key` | the universal Groq key | Your key for the chosen provider |
| `stt_api_key_env` | `JARVIS_STT_API_KEY` | Env var to read the key from (Gemini also reads `GEMINI_API_KEY`) |
| `stt_gemini_model` | `gemini-flash-lite-latest` | Gemini model (auto-falls back if renamed) |
| `stt_base_url` | `https://api.groq.com/openai/v1` | Any OpenAI-compatible STT endpoint (Groq/OpenAI) |
| `stt_model` | `whisper-large-v3-turbo` | Whisper model for OpenAI-compatible providers |
| `stt_language` | `""` | Optional ISO code like `"en"`; empty = auto-detect |

To use **OpenAI** instead of Groq, set `stt_provider` to `"openai"`, the
endpoint to `https://api.openai.com/v1` and the model to `whisper-1` (or
`gpt-4o-mini-transcribe`). Any OpenAI-compatible transcription API works. An
explicit `"openai"` with no key is left alone — it is a choice, not a hole the
universal key should fill.

> **Note on `config.json`:** it must be valid JSON. If it isn't, JARVIS boots on
> defaults and the boot log warns you — a pasted key would otherwise be silently
> ignored.

### Windows microphone permissions & testing

- Windows Settings → Privacy & security → Microphone → enable
  "Microphone access" and "Let desktop apps access your microphone".
- Test the mic first in Windows Settings → System → Sound → Input.
- Offline dictation language: set `"stt_culture"` in `config.json`
  (default `en-US`; must match an installed speech recognizer, e.g. `en-GB`,
  `el-GR`). If no matching recognizer exists it falls back to the system
  default one.
- Prefer the local Google backend instead of cloud?
  `pip install SpeechRecognition PyAudio` (needs Python 3.12 or older for
  prebuilt PyAudio wheels).
- Everything the mic hears appears as **YOU** lines in the communication log —
  that is your live microphone test. If YOU lines appear but JARVIS stays
  silent, the wake word filter is the reason (see next bullet).

### Offline dictation fallback (no key)

When no `stt_api_key` is set, JARVIS uses Windows offline dictation. Because it
is noisy, it adds two accuracy aids:

- **Fixed command grammar (accuracy fix).** Alongside free dictation, JARVIS
  loads a `Choices` grammar containing the wake word (optional) plus every
  built-in command phrase (`what time is it`, `open calculator`, `volume up`,
  `tell me a joke`, `shut down`, `yes`, `no`, …). Windows matches these exact
  phrases far more crisply than free dictation, so saying **"Jarvis"** no longer
  comes back as a random unrelated word. Say a listed phrase and it fires even
  if your accent or mic is imperfect.
- **Confidence gating, with the knob in your hand.** The offline engine used to
  filter itself at a fixed 0.5 before JARVIS ever saw the result, so correctly
  transcribed quiet speech vanished silently — a soft "what's up jarvis" scores
  about 0.4. Since build `2026-10-06.r24` every result arrives with its score and
  with whether the fixed grammar matched it, and JARVIS decides: he acts when the
  grammar hit, when the score reaches **Confidence I need** (⚙ SETTINGS, 0.35 by
  default, slider from *hear everything* to *only clear speech*), or when the
  phrase contains the wake word or the verb of something he can do, in English or
  Greek. And when a phrase really is thrown away he says so — the log names the
  words, the score it got and the gate it missed, and out loud he asks you to
  repeat it, at most twice a minute so he cannot nag.
- Offline dictation is noisy, so: the wake word is matched fuzzily
  ("Jervis", "Harvis" count), and a spoken phrase **without** the wake word
  still runs when it clearly matches a built-in command ("what time is it",
  "open calculator"). Open-ended chatter without the wake word is ignored and
  logged as `(ignored - no wake word)`.
- To change what the grammar recognizes, edit the `COMMAND_CHOICES` list near
  the top of `jarvis.py`; keep phrases lowercase and match your `stt_culture`.

## 6. Making it a "complete AI" (free options)

Built-in commands + Wikipedia lookups work with **no key and no install**.
For full open-ended conversation, pick one:

**A. Free & private — Ollama (auto-detected, no config needed):**
1. Install from https://ollama.com
2. In a terminal: `ollama run llama3.2` (downloads once)
3. Start JARVIS — the log will show `AI brain: local Ollama (...)`.

**B. Cloud API — the shipped Groq key, or any OpenAI-compatible provider:**
- It works out of the box: `MK_85_FINAL-30` carries a free universal Groq key
  inside the program, so a fresh install answers before any key is pasted. The
  brain is tiered — `ai_fast_model` (`openai/gpt-oss-20b`) for short voice
  lines, `ai_chat_model` (`qwen/qwen3.8-27b`) for conversation,
  `ai_heavy_model` (`openai/gpt-oss-120b`) for long or reasoning-heavy asks —
  and `ai_tiering: false` turns that off. All three are names you can change.
  These Groq models have **no image reader**, so a pasted picture is declined
  honestly instead of failing.
- To use your own key: environment variable (PowerShell)
  `setx JARVIS_API_KEY "sk-..."` then restart Thonny, or paste it into
  `config.json` → `"ai_api_key"` (less safe). A key you paste always wins.
- Change provider via `config.json` → `"ai_base_url"` + `"ai_model"`
  (OpenAI, OpenRouter, Groq, LM Studio, ...). A custom endpoint is left alone;
  a local one is never handed the universal key.

**C. Nothing installed:** questions like "what is a black hole",
"who is Nikola Tesla", "explain photosynthesis" are answered from Wikipedia
for free, online.

## 7. Supported commands

Wake word "Jarvis" is required for **spoken** input only (disable in
config.json: `"use_wake_word": false`). Typed input never needs it.
With the wake word ON, speech is two-turn ("Jarvis" → "Yes sir?" → your
request); turning it OFF lets you speak commands in one turn, which feels
noticeably faster. The wake word itself never opens the panel - it answers
out loud and the window stays where it is. **"Jarvis open"** is the phrase
that raises the panel (and undoes a minimise).

Since MK 85 FINAL-16 the name also works with the panel **closed**. A small
wake listener - the same program in `--wake` mode, with no window at all -
starts with your login session: say "Jarvis" to a shut panel and he answers
"Yes sir?" out loud; say "Jarvis open" and the panel starts; say a real
question with his name ("Jarvis, what time is it") and he answers it out loud
in the corner, without waiting for a panel to boot. Since FINAL-19 the
microphone keeps a 1.2 s pause inside one capture and the listener holds a 4 s
window after "Yes sir?", so "JARVIS ... OPEN" said with a breath in the middle
is still one request instead of two sentences - the second of which used to
have no name in it and was ignored. Requests that need the UI, the files, a
timer, the microphone or the session ("open settings", "set a timer", "volume
down", "shut down") still queue the sentence and start the panel, because that
is where they live; the name is put back on the queued sentence so the panel's
own wake-word filter accepts it. Anything without his name is ignored, exactly
as the open panel ignores it, and the listener never writes those words down.
The listener and the panel never share the microphone: the panel stamps a pid
file while it runs and the listener stops capturing until it closes (a killed
panel leaves a dead pid, which the listener recognises and clears, so it cannot
go deaf). SETTINGS → *When my panel is closed* → *Keep listening for my name*
is the switch, and it owns the login entry - `HKCU\...\Run\JARVISWake` on
Windows, `~/.config/autostart/jarvis-wake.desktop` on Linux. Turning the wake
word itself off removes that entry too. The listener reuses the same cloud STT
key, Fish Audio voice and fallback chain as the panel, and writes
`jarvis-wake.log` beside `config.json`.

While the panel is closed, a small minimised MK 42 reactor sits in the
bottom-right corner: three turning rings, twelve ticks and a core that breathes
with the state (dim when idle, brighter while listening, brightest while
speaking). It is the answer to "is he even listening?", it never steals focus,
it hides the moment the panel opens, and clicking it opens the panel. SETTINGS
→ *When my panel is closed* → *Show a status light in the corner* is the
switch; `wake_hud_size` (64 px, clamped 40-120), `wake_hud_corner` and
`wake_hud_margin` are the config keys.

Since FINAL-20 the one-file exe can no longer delete its own runtime. A child
JARVIS used to inherit the bootloader's `_PYI_APPLICATION_HOME_DIR`, reuse the
parent's unpack folder and delete it on exit, which left the parent deaf
(every HTTPS call failing with `No such file or directory:
..._MEIxxxxx\base_library.zip`) and made the next launch die with "Failed to
import encodings module". Every child now starts with a clean environment and
unpacks its own copy. The first panel opened from the listener therefore pays
its own ~7 s unpack, which is why he says "Opening my panel." first.

Also since FINAL-20, missing optional packages install themselves: the boot
check hands its list to pip in the background (`--user` only; Debian's
"externally managed" refusal is answered with `--break-system-packages`, still
into `~/.local`), and the outcome is logged and written to `jarvis-pip.log`
beside `config.json`. SETTINGS → *Install missing packages automatically* is
the switch, `auto_install_timeout` (300 s) bounds the wait, and the heavy
opt-in libraries (mediapipe, opencv-python, numpy) stay off until
`auto_install_heavy_packages` is turned on. A one-file build installs nothing:
it carries its own speech stack and has no pip to install into.

Since FINAL-21 he knows what his own name sounds like. Asked to transcribe
with no context, the recogniser wrote "Java's", "Glove is open.", "Javais" and
"Javis" for "Jarvis", and the listener correctly ignored every one of them -
which reads, from the outside, as "he does not respond". The transcription
request now carries one sentence naming the assistant (`stt_name_hint()`),
which fixed all four phrases and made the request faster (0.9-1.4 s against
1.5 s). A mis-heard name still reaches him too: a consonant frame ("jrvs") is
compared against one word or two or three adjacent words, so "Jalvis",
"Javais", "Javis", "Java's", "Jaelves", "Jar vis" and "Java is open" all work,
while "Travis", "Service", "Nervous", "Harvest", "Javelin", "Jealous" and
"Just a second" stay ignored.

The microphone gate no longer deafens itself. Its noise floor was seeded from
the first 0.2 s of each capture with a 3.5x multiplier, so a capture that
opened while he was already speaking took his own voice for the room and set a
gate above it - "JARVIS" said promptly was never recorded. The floor is now
the quietest window seen (falling at once, creeping up slowly) and the gate is
1.6x above it with a floor of 140. When nothing is captured, `jarvis-wake.log`
now says which of the two things happened: "the room reached 350, the gate was
640, so the microphone never opened", or "captured 0.1 s above the gate but
that is too short to be a sentence". A sentence that comes close to the name is
quoted in full; `wake_log_heard: true` in `config.json` quotes every ignored
sentence instead.

Since FINAL-22 his memory is long-term. The old store kept the last thirty
exchanges and deleted the rest, and a fact only existed if the sentence matched
one of seven patterns, so a week of talking left almost nothing behind. Three
things changed. An append-only journal (`jarvis_memory-journal.jsonl`, beside
the memory file) keeps every exchange - one line each, appended and never
rewritten - so the thirty turns the brain reads verbatim are a window onto a
record that is never truncated. Every sentence is now asked what it teaches,
silently, and the durable answers are kept (names, ages, favourites, where you
live and work, allergies, family, what you drive and use), with a new value
replacing the old one and sentences that would age badly ("my battery is low")
refused. And the days that fall out of the prompt window leave a digest - how
many exchanges, the words it was about, the sentence worth quoting - which
travels with each question, so "what did we talk about last Tuesday" has an
answer. The headless wake listener now shares that memory instead of answering
from an empty brain, facts are recalled by relevance to the question rather
than by recency alone, JARN carries the journal with the memory file, and the
thirty turns already on disk are written into the journal on the first start of
this build. The knobs are `memory_long_term`, `memory_max_facts` (400),
`memory_recall_facts` (12), `memory_digest_days` (14) and
`memory_journal_max_mb` (8). The digest is built locally: no network call, no
tokens.

Since FINAL-23 a finished build publishes itself. The last step of
`make_deb.py` and `make_exe.py` pushes the artifact to every JARN account the
machine knows - the servers in `jarn_publish.json`, the account a folder is
already signed in to (`jarn_session.json`), and `jarn_url` + `jarn_username` in
`config.json` - under a name that carries the build (`JARVIS-MK_85_FINAL-23.exe`,
`jarvis-MK_85_FINAL-23.deb`), with the `.md5` beside it and a `jarvis-builds.json`
list of every published build. The same account found in two places is one
upload, and its password and token are merged, so a stale token or a mistyped
password cannot hide the working credential. Older builds of each kind are
pruned past `keep` (default 3) together with their digests; only names of the
form `JARVIS-<stamp>.exe` / `jarvis-<stamp>.deb` with a digit in the stamp are
ever candidates, so your own files are never touched. An account that is asleep
or refuses is reported and the build carries on; `--no-publish` (or
`JARVIS_NO_PUBLISH=1`) keeps a test build local. `jarn_publish.example.json` is
the template. The same release fixes the two things that made JARN awkward on
the tablet: **START THE SERVER ON THIS DEVICE** is now on the signed-in page as
well, so a server that stopped (a reboot ends it) can be restarted without
SIGN OUT and retyping the password, and a signed-in account on `127.0.0.1`
starts the server and retries once by itself. A server on another port or
another machine is never started here - that would create a second, empty
account store and look exactly like "my account was deleted". Finally, in wake
mode the corner reactor has a small row under the core: **–** hides the core and
leaves him listening (he returns when the panel closes or when you say his
name), and **✕** stops JARVIS completely. Both are drawn on the same canvas as
the core, so the listener still costs one small window.

Since FINAL-24 the JARN page answers the only question a list of builds raises:
*is there anything here for me?* The signed-in page carries **Updates
available: N**, where N counts updates and not files — the `.exe` and the
`.deb` of one build are one update, and the `.md5` belongs to it. Pressing the
line lists each build with its files, sizes and date, and **GET THEM ALL**
fetches them into `~/Downloads/JARN`. The build this device is running is never
offered, nor an older build on the server (it is history, not an update), nor
one already fetched here; those stamps are remembered in `jarvis-updates.json`
beside the session, so the count does not come back after a restart. It is
computed from the file list the account refresh already carries, so it costs no
extra request, and fetching deletes nothing on the server — the server keeps the
newest builds of each kind so a device that was off for a week can still catch
up.

Since FINAL-25 every JARN download draws its own progress: a line naming the
file and the percentage (`Downloading JARVIS-MK_85_FINAL-24.exe - 42%`), a bar
that fills from a callback fired while the reply is still arriving, and under
it the time left, how much of how much, and the speed
(`1 min 05 s left · 3.4 MB of 8.1 MB · 2.1 MB/s`). The estimate uses the speed
of the last few seconds, so it settles instead of counting down from a guess.
GET THEM ALL draws one bar for the whole batch — so "time left" answers "when
is all of it here" — and RESTORE FROM JARN uses the same bar. Nothing polls
while the page is idle: the widgets are packed away and the timer runs only
while a transfer is moving.

Since FINAL-28 the voice is Fish Audio's cloud TTS. Piper — a local ONNX model
driven through `piper.exe` — is gone: no `.onnx` file, no `piper/` folder in the
payload, no child process per sentence. Speech is rendered by the official
`fish-audio-sdk` (`from fishaudio import FishAudio`) with the owner's reference
voice (`fish_reference_id`, model `fish_model`, both defaulted in the program) and
written as a WAV, so the winsound purge that makes barge-in work, the clip
loudness the scope plots and the `N RENDER(S) / M WAIT(S)` counters keep working
unchanged. Fish streams the clip as it renders and sends placeholder RIFF and
`data` sizes, so `wav_fix_sizes()` patches them before the file is played or
measured — an unpatched file reports 48695 seconds of audio. An answer is still
split into chunks of up to three sentences / 42 words, because every request is a
network round trip; `voice_speed` reaches the SDK as its `speed` in the measured
0.90–1.10 band. Markdown (`*`, `#`, backticks, link URLs, bullets) is stripped
once on the voice thread, so `**bold**` is heard as words. The chain is
`fish → edge → pyttsx3 → espeak → sapi`: with no network or no SDK the offline
voices still answer. The English reference voice cannot read Greek, so a Greek
answer skips Fish and goes to edge-tts's `el-GR` voice, and the SETTINGS row
(config key `edge_voice_el`) names the voice it will use instead of going silent.
The key travels in the program like the brain key (config.json first, then
`FISH_API_KEY`), the `.deb` installs the SDK with pip on first start
(`python3-pip` is a Depends), the `.exe` carries the package with
`--collect-all`, and the boot probe reports the SDK version, model, reference and
key source.

Since FINAL-30 the online brain is the owner's **Groq** key with three named
jobs instead of one model doing everything. `openai/gpt-oss-20b` is the fast
reply — short spoken lines, measured ~0.12–0.38 s; `qwen/qwen3.8-27b` is general
conversation and structure, ~0.12–0.43 s with `reasoning_effort: "none"` (zero
hidden tokens); `openai/gpt-oss-120b` is the heavy model for long, code-shaped
or explicitly reasoning asks, ~0.3 s at low effort and ~1–2.4 s at high, which
is the reason to send it only those jobs. `ai_tiering` (on) chooses the first
model from the shape of the sentence — nine words or fewer with no explanation
marker start on the 20B, a normal question on the Qwen, and 28+ words, a code
fence, two question marks, digit arithmetic or a heavy-reasoning verb on the
120B — and the other two stay in the cascade as fallbacks, so a wrong guess
costs one hop, not an answer. Each name is a SETTINGS-editable key
(`ai_heavy_model`, `ai_chat_model`, `ai_fast_model`); setting all three to the
same value makes it one model again. The reasoning dial is per model because
Groq rejects `"none"` on the gpt-oss family ("must be low, medium, or high")
and accepts it on Qwen: fast is `low`, chat is `none`, heavy is `high`. The
ears moved with the brain: `whisper-large-v3-turbo` transcribed a real spoken
WAV in 0.56 s, and `stt_provider` now ships as `groq`.

Two traps were measured, not guessed. Groq sits behind Cloudflare, which
answers Python's default urllib user agent with an empty `403 error code: 1010`
— indistinguishable from a refused key. Every cloud request JARVIS makes now
names itself (`JARVIS_USER_AGENT`), chat and Whisper and the Gemini paths
alike; if a middlebox ever strips that name and the block returns, the failure
sentence says the provider blocked this machine instead of blaming your key. And the key moved providers: a config written by FINAL-29 carries the
retired Google key beside a Gemini endpoint and model, so `load_config` moves
the exact retired value to the Groq key and repoints base, chat model and
Whisper in one pass; a key you pasted, a custom endpoint and a local Ollama
server are never touched, and matching is exact so a personal Google key is
safe. Those models have **no image reader** on this key, so a pasted picture is
answered honestly ("my Groq brain has no image reader") instead of sending a
request that returns 400. Groq's free tier is metered per model per minute and
per day; a 429 still says "daily allowance used up" rather than blaming the
network. The JARN `jarvis-keys.json` now carries the endpoint, the three tier
names and the Whisper settings as well as the key, so an account restored on a
fresh machine gets the same brain as a fresh install.

Since FINAL-29 a word he mentions is no longer a question about his machine.
The readout router used to act on any sentence carrying a part's name: "Do you
like the new voice i gave you?" was answered *"Listening is switched off, so
nothing is turned into words."*, "i was reading about ram" was answered with his
own memory usage (the word "reading" is a measurement word, so "reading about
ram" looked like a question), and "how much ram does the new phone have" lit the
RAM hologram. `readout_request()` now demands positive evidence that the
sentence is addressed at **this** box, and `sensor_question()` calls it first:
a bare part name (`ram`, `cpu usage`, `my battery`), a question that points at
his own machine (`what's my ram usage`, `is my gpu hot`, `how's the battery`), or
an order (`check my ram`, `show me the linux hologram`). A definition question
("what is ram", "tell me about ram") is explicitly not one of those, and a
sentence about JARVIS himself ("your voice", "do you like my new voice") is
conversation unless it names an action ("can you check my ram"). Everything else
reaches the online brain, which can actually answer it; the hologram picture
appears with the reading, exactly as before, so saying "ram" still shows the RAM
hologram and says the percentage. The guards are whole-word and the suite drives
34 shapes through them, including the exact sentence from his screenshot.

Since FINAL-27 the free online brain is universal. The key used to live only in
the packaged `config.json`, so a settings save, an older first start, or a
`config.json` copied from another machine could leave it empty and the brain had
no key at all — the sentence it said then was "my online brain is unreachable",
which sends you to check a network that was working. The key is now a constant
inside `jarvis.py` itself (carried inside the `.exe` and the `.deb`, not beside
them), it is the default in `DEFAULT_CONFIG`, and `load_config` repairs an empty
`ai_api_key` or `stt_api_key` from it on every start. A key you pasted always
wins, and a local Ollama endpoint is never handed the universal key. Every JARN
account — including one created later — receives a small `jarvis-keys.json` when
you sign in, create it, or publish a build, and a device with no key pulls it on
REFRESH and uses it at once; the file is skipped when the same bytes are already
there, and it is hidden from the files menu. Builds too old to know that file
still get the key from the archive's `config.json` when they press RESTORE: your
private keys stay out unless you tick "include the keys", but the universal one
always travels. Finally the failure sentence tells the truth — a spent free
daily allowance says so, a refused key says the key was refused, a slow provider
says it is taking too long, and only a real network failure says "unreachable".
Groq's free tier is metered per model per minute and per day, so a busy day can
still reach the ceiling; he now says that instead of blaming the internet.

Since FINAL-26 the updates are a button and nothing else: **Updates
available: N** opens its own view (one block per build, its files, and **GET
THEM ALL**), and the normal **Files on JARN** menu lists only your own files —
photos, documents, the archive — never the builds. A line under the heading
points at the button when builds are on the server. Publishing also stopped
re-sending what the account already holds: every `make_deb.py` / `make_exe.py`
run asks the account for its file list first and, when this build is already
there (same name, same size, its `.md5` beside it), uploads nothing and prints
`kept … already has <build>`. A copy with the wrong size is treated as a
broken upload and replaced. New builds still publish themselves, old ones are
still pruned, and the `.md5` sidecars still travel with their build.

When the AI brain is online, conversational sentences ("who are you",
"how are you", or a greeting with a question attached like "hello, who are
you?") are answered by the brain, not by canned lines. Pure greetings
("hello", "thank you") stay instant canned replies, and with no brain
everything works exactly as before.

| Category | Examples |
|---|---|
| Time / date | "what time is it", "what's the date" |
| Apps | "open calculator / notepad / paint / task manager / settings / word / excel" |
| Websites | "open youtube", "open github.com" |
| Search | "search for quantum computing", "youtube lofi music", "wikipedia Ada Lovelace", "open youtube and search dogs", "search dogs on youtube" (since `r24` the site named in the sentence is the site it searches) |
| Knowledge | "what is a black hole", "who is Nikola Tesla", "explain photosynthesis" |
| Math | "calculate 42 times 17", "what is the square root of 144" — since `MK 42-8` answered **here, offline and exactly**, including percentages ("what is 15% of 80", "18 is what percent of 45"), fractions, word numbers, rounding to places and simple equations ("solve 2x + 6 = 18"). No internet needed (§7.42) |
| Weather | "weather", "weather in Tokyo" (Open-Meteo, no API key) |
| System | "system information", "cpu usage", "memory usage", "battery status", "network status", "cpu temperature" — only when you ask about *this* machine (section 7.3) |
| Volume | "volume up", "volume down", "mute" |
| Controls | "lock the screen", "show the desktop", "toggle fullscreen" |
| Fun | "tell me a joke" |
| Memory | "remember that I like space", "my name is Alex", "what do you remember", "forget that I like space", "clear your memory" (asks yes/no first) |
| Web browsing | "browse https://example.com", "read this page: <url>", "search the web for solar sails", "latest news about NASA" — JARVIS fetches/reads the web himself and answers aloud |
| Conversation | anything else (Ollama / API key / Wikipedia fallback) |
| Power | "shut down the computer", "restart the computer" — **always asks yes/no first**; "abort shutdown" cancels |
| Silent mode | "silent mode", "be silent", "quiet mode", "text only" → answers appear on screen only; "speak again", "silent off", "voice on" → voice returns. Also the `VOICE:` button in the HUD |
| Pictures | "paste picture", "look at this", "what is this image" — or press **Ctrl+Shift+V** / the `IMG:` button, then ask "what is in this picture" (needs an AI brain key, section 6) |
| Screenshots | "take a screenshot", "look at my screen", "what is on my screen" — or **Ctrl+Shift+S** / the `SCR:` button (section 7.8) |
| Timers | "set a timer for ten minutes", "remind me at 6 to call mum", "wake me at 7 am", "list my timers", "snooze", "cancel the pasta timer", "clear all timers" (asks yes/no first) — section 7.7 |
| Super-user | "admin" (or "super user", "sudo") → PIN-protected owner console with profiles, voices, diagnostics, backup (section 7.6) |
| Settings / language | "settings", "preferences", "options" (Greek "ρυθμίσεις", "επιλογές") → the no-PIN Settings panel; or just write/speak in Greek and he answers in Greek (section 7.10) |
| Hand tracking | "hand tracking on" / "hand tracking off" (Greek "παρακολούθηση χεριών") → open palm moves the dot, pinch-and-hold clicks, **two fingers up plus a vertical wave of the hand scrolls the page under the dot**, a fully closed fist drags a JARVIS window (switchable in Settings), and a strip of big buttons appears at the top for a pinch to aim at; size, colour, camera, speed, scroll and hold-time are all in ⚙ SETTINGS (section 7.12). Since `r25` also: *"watch one pinch"* / *"test the pinch"* (he tells you where your click actually went) and *"click through on"* / *"click through off"* / *"out of the way"* (whether his own fullscreen panel may swallow a gesture; **Ctrl+Shift+C** is the same switch from the keyboard). Since `r28` he also answers **"come back"** («έλα πίσω») when a window is sitting on him — section 7.15 |
| Browser control | "browse for me" / "browser control on", "stop browsing" → he drives his own Chrome profile and shows a live preview; "open youtube", "google cute cats" then run inside it (section 7.13). Since `r25` you can also drive *his window*: "move the browsing window to the top left / top right / bottom left / bottom right / the centre", "make the browsing window bigger / smaller / as big as it goes / normal size", "close the browsing window", "show the browsing window". Since `r28` his Chrome opens at the *first browse command*, not at start-up, and he raises his own panel back into view when it does (section 7.15) |
| Hologram | "hologram on" / "hologram off" (Greek «άναψε/σβήσε το ολόγραμμα»), "show me the hologram", "hide the hologram", "rotate the hologram", "spin the hologram faster", "stop the hologram spinning", and **"what holograms do you have"** («τι ολογράμματα έχεις») → he lists the holograms in his `hologram\` folder with the real counts, even when the AI brain is down. Any specs question ("how is my cpu", "what's my battery") shows that machine instead, and since `MK 46` three subjects stand on their own projector base: **"show my hand"**, **"show my brain"**, **"show my voice"** («δείξε το χέρι μου / το κεφάλι μου / τη φωνή μου») (sections 7.27 – 7.41). Since `MK 47` all 368 pictures are a **plexus**: thin azure lines and glowing beads only, nothing filled, on a soft teal glow with dust behind it. Since `MK 48` they stand on an **Iron Man stage**: a projector cone and lamp under the three free-standing subjects (who float clear of the pad), telemetry pins with line icons at the frame edges, two floating schematic panels, and corner brackets with a tick ruler around every projection. Since `MK 49` the laptop's deck carries a **real keyboard** again (five rows of glowing caps, a spacebar and a trackpad), the live numbers print on a framed **HUD plate** in a strip under the projection instead of inside a hole in the deck, and the plexus lattice closed from 30 to 22 px so the same screen-sized frame reads dense instead of "budget" |
| Meta | "help", "exit" |

### 7.1 Memory (he remembers you)

Everything JARVIS learns is stored in `jarvis_memory.json` next to
`jarvis.py` (plain JSON you can open and edit), and everything you say is
recorded in `jarvis_memory-journal.jsonl` beside it - one line per exchange,
appended, never rewritten.

Three layers, since `MK_85_FINAL-22`:

* **Facts** - what you have told him about yourself. "remember that ..." is
  still the explicit way, and natural lines are learned silently: "my name is
  ...", "I like ...", "my favourite ... is ...", "I live in ...", "I work at
  ...", "I am allergic to ...", "my sister is ...". A new value for the same
  thing replaces the old one instead of piling up, and a sentence that would
  age badly ("my battery is low", "I have a question") is refused.
  `memory_max_facts` (default 400) is the ceiling.
* **The window** - the last `memory_max_turns` exchanges (default 30), sent to
  the brain word for word.
* **The days** - a per-day digest of everything older: how many exchanges, the
  words it was about, and the sentence worth quoting. It is built locally from
  the journal, with no network call and no tokens, and `memory_digest_days`
  (default 14) of it travels with each question.

The brain receives the facts a question is *about* first and the newest after
them (`memory_recall_facts`, default 12), so an allergy mentioned a month ago
still comes back when you ask about peanuts. "what do you remember" reads the
facts, the last exchanges and the recent days back to you; "forget ..." removes
an item from the file, not just from the window; "clear your memory" wipes the
facts, the days and the journal after a yes/no confirmation. The journal is
rotated past `memory_journal_max_mb` (default 8 MB) rather than grown forever.
JARN carries the journal along with the memory file. Nothing leaves your
computer unless you sign in to JARN.

### 7.2 Web browsing (read-only, zero packages)

"browse/read <url>" downloads the page and reduces it to plain text;
"search the web for ..." / "latest news ..." runs a DuckDuckGo search and
reads the top results (including the full top page). The fetched content is
handed to the AI brain as live context, so he answers current-events
questions aloud from what he just read. Fetches are GET-only over http(s)
with a size cap and timeout; nothing is executed and no credentials are
sent. Without a brain, he reads the first sentences of the page instead.

### 7.3 System sensors without psutil

CPU % (GetSystemTimes), RAM % and total (GlobalMemoryStatusEx), battery
(GetSystemPowerStatus) and sensor temperatures (Windows thermal-zone perf
counters, no admin rights needed; NVIDIA GPUs via nvidia-smi when present)
are read through Win32 APIs, so the HUD's CPU / RAM / BAT / TMP rows and the
voice answers work with zero pip packages. Machines that expose no thermal
sensors get a polite "cannot read temperatures" answer.

**He only answers these when you are asking about this computer.** Saying a
sentence that merely *mentions* one of those words must not cut your
conversation short, so a reading needs one of three shapes:

* a short status command — `cpu`, `memory usage`, `check ram`, `cpu temp`,
  `battery level`, `what is the temperature`;
* a hardware word next to a measurement word — "how much memory do I have",
  "processor load", "free memory", "network status", "total memory";
* this machine named **and** a measurement in the sentence — "how hot is **my
  cpu**", "is **my pc** overheating", "check **the battery**", "**my ram** is
  full". Naming the machine alone is not enough: "my memory is bad these days"
  is small talk, not a RAM question.

Anything phrased as a question about the concept instead goes to the AI brain
/ Wikipedia: "what is a cpu", "explain what ram is", "difference between cpu
and ram", "how much memory does that game require", "what is the temperature
of the sun", "do you remember my memory" (that last one is your memory bank,
section 7.1, not RAM). Talking *about* JARVIS himself is never a reading
either — "I think your memory is fascinating" is a compliment, and "**your**
memory" is deliberately not one of the machine phrases. Scheduling words
("remind", "alarm", "timer") always go to section 7.7 first. If he ever
misreads your intent, "system information" always prints the full report.

**The memory figures he quotes are Windows' own numbers.** "memory usage"
answers with the used percent, the gigabytes in use and the gigabytes
installed, all straight from `GlobalMemoryStatusEx`. That total is what the
kernel can actually address, in **GiB** (steps of 1024), so an "8 GB" laptop
reports about 7.7 and a "4 GB" one about 3.9 — the same figure Settings →
System → About shows as "*usable*", a little under the shop label because some
address space is reserved for the hardware. If his number disagrees with yours,
`system info` prints it too and Task Manager's Memory tab is the tie-breaker.

### 7.4 Silent mode (he listens normally, answers on screen only)

Say or type **"silent mode"** (also "be silent", "quiet mode", "text only",
"no voice", "stop talking") and JARVIS stops speaking: every reply is still written to
the HUD log and the communication log, just without audio. Input is
untouched — you can keep talking to him or typing as usual, and the wake
word still works. Say **"speak again"** ("silent off", "voice on", "talk again", "you can
speak") to bring the voice back. The `VOICE:` button at the bottom of the
HUD toggles it with the mouse, and the state is remembered in
`config.json` → `"silent_mode"`, so he stays quiet across restarts until you
turn the voice back on. Handy in a shared room, at night, or when you want
to read a long answer instead of hearing it.

Note that long console output (the admin menus, diagnostics and memory
reports) is *always* displayed only — never read aloud — so it stays usable
even with the voice on.

### 7.5 Pasting a picture (vision)

Copy any image (Print Screen, an image viewer, a browser "Copy image", or an
image file in Explorer), then attach it to your next message in any of these
ways:

- press **Ctrl+Shift+V** (or Ctrl+Alt+V),
- click the `IMG:` button in the HUD,
- say/type **"paste picture"**, **"look at this"**, **"what is this image"**.

Attaching is a deliberate step: JARVIS never watches your clipboard in the
background, so nothing you copied is ever sent anywhere until you ask him to
take it. Once attached, the next message carries it — ask
"what does this say?" or "describe this" and press TRANSMIT. Send an empty
Send an empty
message with a picture attached and he describes it by default. "discard
picture" detaches it again. While a picture is pending the `IMG:` button reads
`IMG: READY` and the HUD shows an `IMG ATTACHED` badge (plus `SILENT` when
silent mode is on and `ADMIN CONSOLE` while the console is open).

No packages are involved: JARVIS asks Windows PowerShell (STA apartment, as
WinForms requires) to read the clipboard bitmap or the copied file and
re-save it as a PNG in `%TEMP%`, then sends it to the brain base64-encoded —
as `inline_data` for Gemini, or as an `image_url` data part for
OpenAI-compatible providers. PNG/JPEG/GIF/WebP/BMP are detected from the
file's magic bytes. The picture is used for that one question only: the
conversation memory stores the text of your question plus an `[image]`
marker, never the image itself, and the temporary PNG is deleted as soon as
it has been used. Your screenshots stay on your machine — the only copy that
leaves is the one HTTPS request to the brain you already configured.

Needs a real AI brain key (section 6, option B) — a vision model such as
`gemini-flash-latest`. Without a key he says the brain must be online rather
than pretending to see.

### 7.6 Super-user console (owner PIN, custom profiles, admin tools)

Type or say **"admin"** (also "super user", "administrator", "sudo",
"open admin console"). Ordinary conversation never triggers it. The first
time, JARVIS asks you to **set a 4-8 digit PIN** and to repeat it; from then
on that PIN proves you are the owner. While the console is open the wake word
is suspended, so you can simply say "seven", "two", "cancel" or the digits of
your PIN and he acts on them.

- The PIN is **never stored as text**: only PBKDF2-HMAC-SHA256 (150 000
  iterations) over a random 16-byte salt goes into `jarvis_admin.json`.
- PIN entry is masked in the communication log.
- Three wrong PINs lock the console for 3 minutes.
- "cancel" (also "back", "exit", "0") leaves the console at any prompt.

Inside, `0` exits and every option is a number (or its name). The tools:

| # | Tool | What it does |
|---|---|---|
| 1 | new profile | Creates a customised assistant for another person |
| 2 | switch profile | Moves the running app into that person's settings |
| 3 | delete profile | Removes one (you must not be standing in it; their memory file is left on disk) |
| 4 | rename assistant | Changes what he calls himself, live |
| 5 | wake word | Sets it, or "off" to answer to anything |
| 6 | personality | formal / friendly / concise / playful — injected into the brain prompt |
| 7 | change voice | Lists up to 15 voices and picks one by number or name; a Piper `.onnx` name switches to that local neural voice |
| 8 | greeting | Custom boot greeting ("default" restores it) |
| 9 | silent mode | Toggles this profile's reply style |
| 10 | diagnostics | One report: uptime, Python, OS, CPU/RAM/temp/battery, network, mic & voice backends, brain, masked key, wake word, personality, silent state, profile, memory, files |
| 11 | voice check | Speaks a short test sentence through the voice engine now in use (option 10 names that engine) |
| 12 | memory report | Facts and turns this profile has stored |
| 13 | wipe memory | Deletes this profile's facts and turns (asks to confirm) |
| 14 | backup files | Zips config + admin + memory into one file and prints the path |
| 15 | change PIN | Old PIN, then new PIN twice |
| 16 | audit trail | The 10 most recent of the last 40 logged owner actions, newest first |
| 17 | factory reset | Erases PIN, profiles, memory **and every timer/alarm** (asks to confirm) but **keeps your API keys** so the brain keeps working |
| 18 | timers and alarms | Reads the whole timer board, including which profile set each one (section 7.7) |

**Profiles** are how you hand JARVIS to someone else without losing your own
setup: each profile keeps its own assistant name, wake word, voice,
personality, greeting, silent mode **and its own memory file**
(`jarvis_memory_<profile>.json`). Switching is instant and live — the brain's
persona and the TTS engine are reconfigured on the spot, no restart — and
each person's conversations and facts stay in their own file, so Maria never
sees what you told him. Delete a profile and its memory file remains on disk
in case you change your mind.

Destructive tools (13, 17) always answer with a confirmation prompt first,
like the shutdown commands.

### 7.7 Timers, reminders and alarms

He keeps a schedule. Say it the way you would say it to a person:

| You say | What he does |
|---|---|
| "set a timer for ten minutes", "countdown 20 minutes" | Fires in 10 minutes: "Your timer 'pasta' is finished." |
| "remind me to call mum at 6", "remind me tonight to lock the door" | Fires at 18:00 (the next 6 that comes) and reads your label back |
| "wake me at 7 am", "set an alarm for half past six tomorrow" | Fires at 07:00 with an alarm phrasing, "I will wake you." |
| "in an hour tell me to stretch", "after 45 minutes remind me ..." | Duration phrases with "in/after/within" work too |
| "every morning at 8 remind me to water the plants" | `daily` repeat: it re-arms itself for the next day |
| "list my timers", "what reminders do I have", "how many alarms are running" | Reads the board with countdowns |
| "snooze", "snooze 15 minutes" | Pushes the alert (or the one that just fired) forward |
| "cancel the pasta timer", "cancel 2" | Removes one entry by label or number |
| "clear all timers" | Wipes the board — **asks for a "yes" first**, like shutdown |

Spoken numbers are understood ("twenty two minutes", "five thirty", "half an
hour"), as are day parts (morning 08:00, noon, afternoon 15:00, evening 19:00,
tonight 21:00, midnight), and "tomorrow"/"tonight" roll the date over. When a
bare hour could be AM or PM he picks whichever comes next, unless the sentence
says otherwise ("wake me at 6" is 06:00, "remind me at 6" is 18:00).

How it behaves:

- Stored in `jarvis_timers.json` next to `jarvis.py` as plain JSON. Kill the
  app, reboot the machine, he still knows what was pending.
- An entry whose time passed while JARVIS was closed fires the moment he
  boots, announced as "This came due while I was away: …".
- The HUD draws the three soonest items as a live azure `◈ 04:12 pasta`
  countdown line, updated every animation frame. *(It was amber until `MK 43`,
  when the panel took the hologram's blues — §7.43.)*
- A due item chimes (three ascending tones through the PC speaker, no
  packages needed), flashes the window to the front for ~1.8 s, logs
  `TIMER DUE - …` and speaks the line. In **silent mode** (7.4) the chime is
  skipped and the message is displayed only — but the window still flashes,
  so a timer cannot be missed silently.
- Fired alerts stay on the board for an hour so "snooze" and "cancel that"
  still work right after they went off; after that they are pruned.
- Timers are shared by the whole machine, but each entry records the profile
  that created it, so `admin → 18` shows who set what and switching people
  never loses an alarm.

### 7.8 Screenshots and "look at my screen"

Three ways to show him your display, all zero-dependency (a PowerShell
`CopyFromScreen` call — no mss, no pywin32):

- the `SCR:` button in the HUD (reads bright azure `SCR: READY` when a capture is
  attached — it was green before `MK 43`), **Ctrl+Shift+S**, or
- saying/typing **"take a screenshot"**, **"look at my screen"**, **"what is
  on my screen"**, **"read my screen"**, "save a screenshot".

What happens:

| Phrasing | Result |
|---|---|
| "take a screenshot" / `SCR:` button / Ctrl+Shift+S | Saves a PNG to `Pictures\JARVIS\screenshot_<stamp>.png`, attaches it, and keeps the **file** for you. Ask "what is in it" and he reads it |
| "look at my screen", "what is on my screen right now" | Captures to `%TEMP%`, answers you straight away, then **deletes** the file — nothing is left behind |
| "take a screenshot and save it, then tell me what the error says" | Both: keeps the file *and* answers |

Notes:

- Multi-monitor: it captures the whole virtual desktop (every screen, joined).
- The capture runs on a worker thread, so the HUD never freezes mid-animation;
  a second click while one is in flight is ignored.
- Change the folder with `config.json` → `"screenshot_dir"` (empty = the
  `Pictures\JARVIS` default).
- Reading the picture needs a vision-capable brain key like any other picture
  (section 6, and 7.5). Without a key he still saves the file and tells you
  where it is.
- He never captures on his own: only an explicit request takes a screenshot.

### 7.9 Running it on another computer: `JARVISBUND` (USB-stick copy)

`JARVISBUND\` is a self-contained copy you can hand to a friend: about 106 MB,
no pip installs, no installer, nothing written outside the folder.

```
JARVISBUND\
  jarvis.py          the program (same build as this folder)
  config.json        your settings, key included - nothing for the friend to do
                     (hand tracking + browser control default to OFF)
  Run JARVIS.bat     double-click launcher: finds python, checks Tkinter
  README-FIRST.txt   the two-minute guide for whoever gets the stick
  README.md          these docs
  hand_landmarker.task   MediaPipe model so hand tracking is ready to switch on
  piper\             piper.exe + onnxruntime DLLs + espeak-ng-data + the
                     en_GB neural voice (the calm male voice travels with it)
```

The stick boots and fully works on a bare Python — voice, vision, AI brain,
cloud speech, timers. The two opt-in extras each add one requirement on the host
that the bundle deliberately does not force on everyone: **hand tracking** needs
`pip install mediapipe opencv-python numpy` + a webcam (the `.task` model already
travels), and **browser control** needs Google Chrome + `pip install
websocket-client`. Without them, those toggles just print what is missing (and
the boot log lists every one of them with the exact `python.exe` to install into)
and JARVIS carries on — see sections 7.12 and 7.13.

Why he sounded like the old Windows voice on another PC: JARVIS looks for
`piper_dir` in that order — the configured path, **`piper\` next to
`jarvis.py`**, then `C:\piper`. On a machine with no `C:\piper` he fell through
to `System.Speech`, which is exactly the robotic voice you heard. The bundle
fixes that by carrying its own `piper\` folder, found wherever the stick is
mounted (`E:\`, `F:\`, anywhere) because a relative `"piper_dir": "piper"` is
resolved against `jarvis.py`, not against the current directory.

To make it: put the folder `C:\piper` (or at least `piper.exe`, the two
`onnxruntime*.dll`, `piper_phonemize.dll`, `espeak-ng.dll`, `espeak-ng-data\`
and the `.onnx` + `.onnx.json` voice pair) inside `JARVISBUND\piper`, then run

```
python make_bundle.py
```

which refreshes `jarvis.py`, `README.md` and `config.json` from your development
copy, forcing only the three portable settings (`piper_dir` → `piper`,
`piper_model`, empty `screenshot_dir`). **Run it again after every change to
`jarvis.py`**, otherwise the stick keeps an old build. Your own `config.json` is
only ever read, never rewritten.

The API key goes along by default (`stt_api_key`, and `ai_api_key` if you set
one), because a friend who is not technical should be able to double-click one
file and get the real JARVIS: AI conversation, web browsing, vision and cloud
speech recognition, with nothing to configure. To ship a key-free copy instead,
run `python make_bundle.py --no-keys` — the offline skills still work, and the
AI answers come from Wikipedia rather than the brain.

Know what that means before you hand it over: **the stick carries a password
that spends your quota.** It is fine for a stick you physically hand back, and
it is not fine for a folder someone uploads somewhere. Print the warning in
`README-FIRST.txt` for your friends, and if the key ever escapes, revoke it in
the provider console and paste the new one into the sticks' `config.json`. If
the machine has no internet at all, JARVIS says so once and keeps working
offline — voice, timers, screenshots, readouts, math, Wikipedia.

A fresh copy also gets its own `jarvis_memory.json`, `jarvis_admin.json` (the
owner PIN is set again on that machine) and `jarvis_timers.json` the first time
it boots, so nothing you taught your JARVIS travels with the stick. Delete those
three files to wipe a copy clean. Requires Python 3.8 or newer on the host (the
launcher says so in plain words if it is missing); Tkinter comes with the normal
Windows installer.

### 7.10 Greek language (Ελληνικά) and the Settings panel

JARVIS now hears and answers in **Greek** as well as English, and has a normal,
**no-PIN Settings panel** for everyday preferences. (The secret owner console in
section 7.6 is separate and still PIN-protected — the Settings panel never
exposes keys, profiles, memory wiping or any destructive action.)

**Open the Settings panel** by clicking **⚙ SETTINGS** in the bottom bar, or by
saying/typing **"settings"**, **"preferences"**, **"options"** — in Greek,
**"ρυθμίσεις"** or **"επιλογές"**. The panel is taller than most laptops' screens
now that it carries hand tracking and browser control, so its body **scrolls**
(mouse wheel or the bar on the right) while the title and the APPLY / TEST VOICE /
CLOSE buttons stay pinned where you can always reach them. It offers:

| Control | What it does |
| --- | --- |
| **Language** | `Auto – match my words`, `English`, or `Ελληνικά (Greek)`. Auto answers in whichever language you just used |
| **Assistant name** | What he calls himself (also the boot greeting) |
| **Wake word** + *Require it for voice* | The spoken trigger word, and whether voice input needs it (typed input is always accepted). Greek wake words work — accents are ignored when matching |
| **When my panel is closed** | *Keep listening for my name* runs the resident wake listener at login and whenever the panel closes: the bare name answers "Yes sir?" without opening anything, a question is answered out loud in the corner, and "Jarvis open" raises the panel. It listens only for the name, so turning *Require it for voice* off switches it off as well. *Show a status light in the corner* draws the small reactor that says he is listening and opens the panel when clicked. *Install missing packages automatically* lets the boot check hand its list to pip in the background (heavy opt-in libraries stay off until `auto_install_heavy_packages`) |
| **Personality** | default / formal / friendly / concise / playful — injected into the AI brain prompt |
| **Voice** + **Test voice** | Picks an installed Piper `.onnx` or edge-tts neural voice; *Test voice* applies and speaks a sample in the chosen language |
| **Speech rate** | One slider (−5 slow … 0 … 5 fast) that drives edge-tts, pyttsx3 and Windows System.Speech together |
| **Silent mode** | Show replies on screen only, don't speak (same as the `VOICE:` button) |
| **Start in fullscreen** | Whether the HUD opens maximised |
| **Restore defaults** | Reloads the factory values into the panel; click **Apply** to keep them |

**Apply** writes the changes live (no restart), saves them to `config.json`, and
mirrors the profile-owned ones (name, wake word, personality, voice, silent mode)
into the active profile so they survive a reboot. Changing the **Language** also
restarts the microphone backend, because Windows offline dictation locks its
recogniser culture (`en-US` / `el-GR`) at start-up.

**How the two languages work.** Greek you type or say is translated to canonical
English *before* the single command parser sees it, so every existing skill works
in both languages with no duplication. JARVIS's replies are translated once, at
the point they are shown/spoken, so no command has to know the active language.
Accents and the final sigma (ς/σ) are folded, so «τι ωρα είναι» and «τι ώρα είναι»
match alike. Anything the translator does not know passes through untouched — an
English answer beats no answer — and open-ended Greek questions go to the AI
brain, which is instructed to **answer in Greek**.

Relevant `config.json` keys:

| Key | Default | Meaning |
| --- | --- | --- |
| `language` | `auto` | `auto`, `en`, or `el`. Pinning one also sets the offline dictation culture and the cloud speech-to-text language for you |
| `tts_backend` | `auto` | `auto` (Piper → edge-tts → pyttsx3 → System.Speech) or force one of `piper` / `edge` / `pyttsx3` / `sapi`; an unavailable forced engine falls back to auto instead of going silent |
| `voice_speed` | `0` | −5…5 speed offset applied across the voice engines |
| `edge_voice_el` | *(unset)* | Optional Greek edge-tts voice; defaults to `el-GR-NervosNeural` |

### 7.11 Talking faster: speech latency

Long answers used to sit silent for 2–3 seconds before the first sound, because
the local Piper voice reloads its neural model on every call and, worse, had to
render the **whole** multi-sentence reply before playing any of it. Two changes
fix that:

- **Sentence streaming.** A reply is split at sentence boundaries; JARVIS
  renders and starts speaking the **first sentence** immediately, and while it
  plays sentence 1 it renders sentence 2 on a background thread, and so on. A
  five-sentence answer now begins about one sentence in instead of after all
  five, and the gaps between sentences disappear because the next clip is always
  ready before it is needed.
- **Boot warm-up.** At start-up JARVIS silently renders one throwaway clip to a
  temp WAV (then deletes it), so the Piper process and the OS file cache are
  already hot by the time he answers you.

Both are automatic — nothing to switch on. Short replies are unaffected.

### 7.12 Hand tracking: drive the pointer with your hand

An **opt-in** webcam feature: your open palm moves a dot on screen (blue by
default, any colour you like), a thumb-and-index **pinch sends a real click**,
**two fingers up and a vertical wave of the hand scrolls the page** under that
dot, a closed fist **grabs a JARVIS window** and lets you drag it, and a strip of
deliberately oversized buttons sits across the top of the screen so the gestures
have something worth hitting. Nothing about your mouse or
desktop is changed — the click is delivered to the window that is *under the dot*,
never to the overlay itself. Two builds had to say that honestly: `2026-10-06.r25`
found the fullscreen HUD was covering every pixel, so a perfect pinch clicked my own
panel and a wheel wave scrolled nothing, and `2026-10-06.r27` found that no gesture
click had ever left the process at all — `SendInput` was being handed a struct of the
wrong size and Windows rejected every one of them. See
**[Where a click actually goes](#714-where-a-click-actually-goes-r25-r26-and-r27)**
below.

Turn it on with **⚙ SETTINGS → Hand tracking → "Control the pointer with my
hand"**, or just say **"hand tracking on"** (Greek: «παρακολούθηση χεριών») and
**"hand tracking off"** when done. It starts immediately; the camera is opened
only while it is on and released the moment you switch it off. By default **the
dot is drawn only while the camera can see your hand** — show an open palm and it
appears; take your hand away and it disappears. Tick **Keep the dot on screen** to
leave it parked where you last had it instead (see the troubleshooting table if it
never shows at all).

| Gesture | Effect |
| --- | --- |
| **Open palm** (three or more of index/middle/ring up) | The dot follows your palm; move it anywhere |
| **Two fingers up** (index + middle raised, **ring** folded — the pinky and thumb do not matter, `r25`) **then wave the hand down or up** | Scrolls the page under the dot: down the screen goes down the page, up goes back. The dot deliberately **holds still** while you wave, because Windows gives the wheel to whatever sits under the pointer — the page moves, not the cursor. A wave never clicks and never grabs. New in `2026-10-06.r24`, gate loosened in `r25` |
| **Closed fist** with the dot **over a JARVIS window** (HUD / Settings / browser preview / hand bar) | Grabs that window and drags it while you hold the fist. Open your palm to let go — the new position lasts for this session only, nothing is saved. A fist over empty desktop deliberately does nothing (only JARVIS's own windows are grabbable). Since `r23` a grab has to be *proved*: the free fingers have to be folded right into the palm, and since `r24` the **index has to be folded too**, so pointing at the screen with one finger drags nothing. Un-tick **A closed fist may grab and move a JARVIS window** and window-dragging is gone entirely — the dot and the click keep working |
| **Pinch and hold** (thumb tip touching the index tip, held for a beat) | A single real left-click at the dot. The other fingers may be straight or curled — since build `2026-10-06.r22` a pinch passes by **either** of two independent proofs (reaching far enough out, **or** a straight index with nothing else up), so no single guessed number can turn a click back into a grab. Since `r23`, when a pose genuinely could be either, **the click wins**, and since `r24` **the first pinch is the pinch** (see below) |
| **The hand bar** (`BE QUIET · MIC ON · HELP · SETTINGS · HIDE BAR`) | Five buttons about 50 px tall that a pinch can actually land on, because the HUD's own controls are a quarter of that size and a palm at arm's length cannot hit them repeatably. Each one says what it will do next (**BE QUIET** / **VOICE ON**, **MIC ON** / **MIC OFF**), they appear only while hand tracking is on, and a **fist on the bar drags it** out of the way. New in `r24` |

What makes this feel natural:

- **Hold-to-act.** A gesture only fires after you have held it steady for about
  a sixth of a second. Closing your hand into a fist passes through a
  thumb-meets-index frame on the way — without the hold that flicker used to
  read as a pinch and fire a stray click. Now it can't: a real pinch is *held*,
  a closing flicker is not.
- **The first pinch is the pinch.** That hold used to require the *same* reading
  in every consecutive frame, and the camera does not deliver one: MediaPipe
  drops the pose for a frame now and then, so a pinch that flickered once started
  its count from zero. That is precisely the "it does nothing until I pinch two or
  three times" you reported. Since `r24` a pinch is an **episode**: the clock
  starts at the first pinch frame and keeps running across any gap shorter than
  a fifth of a second, and a hand that simply leaves the frame is given a full
  second of grace before its gesture state is thrown away. Only a *deliberate
  different pose* (open palm, fist, the scroll pair) cancels an episode, so the
  flicker on the way into a fist still cannot click. **Pinch hold time** in
  Settings moves the line from 0 ms (clicks the instant it sees it) to 400 ms.
- **It answers fast enough to feel like a mouse.** `r24` rebuilt the capture path
  for latency, not accuracy: the webcam is opened through **DirectShow** with MJPG
  at 30 fps and a one-frame buffer (Media Foundation buffers several frames ahead,
  which is what made the dot trail your hand), the frame is shrunk to 320 px
  before MediaPipe sees it, and a fixed 8 ms sleep that used to throttle every
  loop was deleted. The status line now prints both rates — `speed: 29 fps
  detected through DirectShow` — so if the dot is still late you can tell whether
  the camera or the model is the bottleneck (it says so in words when detection
  is).
- **Scrolling by waving.** Two fingers up is a distinct pose, and while you hold
  it the dot *parks*: the palm's own height is tracked instead, and every 4.5 % of
  a screen height you travel becomes one wheel notch at the dot, down for down the
  page and up to go back. The travel accumulates, so a slow drift still scrolls
  and a fast wave cannot run away with it; a wave that Windows refuses to roll (a
  page that takes no wheel input) is reported once, in words. Un-tick **Two
  fingers up + a hand wave scrolls the page** and the pose does nothing at all.
  Since `r25` the pose is read by what is *down*, not by what else is up: index +
  middle raised with the **ring** folded is a scroll, whatever your pinky or thumb
  are doing, because holding your hand sideways used to raise the ring too and
  silently cancel every wave.
- **Gestures need something to hit.** A pinch that can click a 50 px button is a
  feature; a pinch that can only click a 24 px HUD label is a frustration, which is
  why hand tracking now brings its own **hand bar**: five oversized buttons,
  always on top, relabelled to say what they will do, and draggable with a fist.
  Un-tick **Show the big-button hand bar** to keep the screen bare.
- **A pinch has two ways to prove itself.** The first is *where* the thumb and
  index meet: how far out from your wrist the contact point sits along the palm's
  own axis, in hand sizes (your knuckles are 1.0). Pinching reaches out, closing
  the hand folds, so the two separate — but only if the line is in the right
  place, and the right place differs from hand to hand. `r21` put it at a fixed
  1.18 measured on a *modelled* hand, and real hands pinch below that, which is
  why a pinch kept reading as a fist. Since `r22` the line comes from **your**
  hand (learned live, or measured by the button below), and a pinch that falls
  short of it can still click through the second proof: the index finger held
  **straight** while nothing else is up. Bent-finger pinches fail the reach test
  and pass the straightness test; a fist fails both.
- **A fist has to prove it is a fist.** Asking a pinch to out-prove a grab was the
  wrong way round, because plenty of people pinch with their fingers curled. So
  since `r23` the *grab* carries the burden of proof: each free finger is measured
  by how far its own tip has folded back towards its knuckle, relative to the
  length of its own three bones (1.0 = stretched out, under ~0.5 = tip back in
  the palm), and a hand only grabs when even its **least-folded** free finger
  reads *below* the gate (0.62 by default, and the status line calls it `shut`).
  Since `r24` the index is part of the test as well: every finger the camera can
  see has to be folded, so raising one finger to point at the screen grabs
  nothing. Half-closed is not closed. Nothing about the dot or the click changes.
- **When a pose could be either, the click wins.** A hand that pinches with
  everything folded in matches both readings. By default JARVIS takes the
  harmless option and clicks; tick **Fist wins over the click when a pose could
  be either** to give grabbing priority instead. **MEASURE MY HAND** decides this
  for you from your own two poses and writes the switch accordingly.
- **Grabbing is optional.** Un-tick **A closed fist may grab and move a JARVIS
  window** and a fist does nothing at all, no matter how it reads — the dot keeps
  following your palm and a pinch still sends a click. The first time it happens
  while tracking is on, the log says so instead of leaving you wondering whether
  the camera died.
- **Your hand is the ruler.** While you use the dot, JARVIS quietly notes how far
  your fingertips reach when the palm is open and sets the pinch line at a share
  of *that* (the slider chooses the share). Nothing to do, nothing to fill in —
  but it means the threshold is yours, not a guess. **Learn my reach as I use my
  hand** turns it off if you would rather the numbers never moved.
- **Reliable finger counting.** Each finger is judged by how *straight* it is
  (tip-to-knuckle reach compared with its own bone lengths) rather than by
  distance from the wrist, so it reads correctly at any rotation, any tilt and
  any distance. The pinky is never counted — resting it on the palm while you
  pinch no longer turns a click into a grab.

**Customising it** — everything below is in **⚙ SETTINGS → Hand tracking**, and
applies the moment you press APPLY, without restarting:

- **Pointer speed** (1–10): how far the dot travels for a given hand movement.
- **Mirror my movements**: on by default, behaves like a mirror.
- **Dot size** (24–96 px) and **Dot colour** (swatch + standard colour picker) —
  make the dot big and bright if you cannot see it on your monitor.
- **Camera** (index 0–10) with a **scan** button: lists every webcam JARVIS can
  actually open, so a built-in camera that lost index 0 to a phone webcam is a
  one-click fix.
- **Keep the dot on screen**: leaves the dot parked where it was when your hand
  leaves the frame instead of vanishing (off = the old behaviour).
- **Measure my hand (fix pinch)** — the button to press when *pinching grabs
  instead of clicking*. It opens the camera if it is closed, then asks for three
  poses, three seconds each: **open palm → pinch → fist**. Your own numbers come
  out of it and are saved to `config.json`: the reach line is placed in the gap
  between where *your* pinch meets and where *your* fist meets, the straightness
  gate between *your* pinch's index and *your* fist's, the fingertip-gap gate is
  only ever loosened to fit your pinch, and the **fold** gate — how shut a fist
  has to be to grab — goes between *your* pinch's folded fingers and *your*
  fist's. It also sets which of the two wins an ambiguous pose: **fist** when your
  fingers really do fold that far while pinching (your grab is safe), **pinch**
  when they do not (then the click takes every doubtful pose, which is the only
  way to stop a pinch grabbing). Nothing is saved unless the two poses actually
  separate, the panel prints every measured number either way, and no gesture
  fires while it is measuring (a pinch that clicked mid-measurement would be
  clicking your desktop). If your pinch and fist meet at the same spot, the report
  says so and tells you to stretch the index out when you pinch — that is the
  second proof doing the work.
- **Pinch reach** (0.45–0.92, default 0.68): the share of *your own* open-palm
  reach a pinch has to clear. Slide it down ("easy") if pinches still grab, up
  ("strict") if a closing hand clicks. Once MEASURE MY HAND has set a line, that
  line wins and this slider sits idle.
- **Learn my reach as I use my hand** (on by default): JARVIS keeps noting your
  open-palm reach so the line follows your hand and your distance from the camera.
  Ticking it off freezes the assumed value instead.
- **Fist wins over the click when a pose could be either** (off by default): which
  of the two claims a pose that matches both readings — thumb on the index,
  fingers folded in. Left off, that pose clicks; ticked, it grabs a window. The
  click is the safer default, since a missed grab costs you one retry and a
  misfired grab costs you a dragged window.
- **A closed fist may grab and move a JARVIS window** (on by default): un-tick it
  and window-dragging is removed — a fist does nothing at all, while the dot, the
  pinch-click and everything else stay exactly as they were.
- **Pinch hold time** (`r24`, 0–400 ms, default 120): how long the pinch has to be
  held before the click goes out. Slide it towards *instant* if the first pinch
  does nothing and you would rather not wait for the episode logic; slide it
  towards *must hold longer* if closing your hand keeps clicking by accident. It
  only moves the pinch — the grab keeps its fixed hold.
- **Two fingers up + a hand wave scrolls the page** (on by default): un-tick it and
  the two-finger pose does nothing, and the log tells you it is switched off rather
  than leaving you waving at a dead camera.
- **Show the big-button hand bar** (on by default, Greek: *Δειξε την μπαρα με τα
  μεγαλα κουμπια*): puts the five oversized buttons across the top of the screen
  whenever hand tracking is on. **HIDE BAR** on the bar itself takes it down for
  the session; the tick box brings it back.
- **Live status line**, refreshed every two seconds: whether tracking is on, how
  long ago a hand was last seen, exactly what the camera measured, and since `r24`
  how fast it is really running —
  `pose: pinch / touch 0.12 (max 0.45)  meet 1.21 (line 0.95, learned reach 1.78)
  / index 0.88 (needs 0.78)  fingers up 1 / fold 0.71 (shut under 0.62)  pinch
  wins` and `speed: 29 fps detected through DirectShow`. Hold a pose up and read it: `meet` has to be past `line`, **or** `index`
  past `needs`, for a click, and only a hand whose `fold` is *under* `shut` can
  grab. If the numbers say pinch and nothing clicks, the camera is fine and the
  threshold is not — press MEASURE MY HAND. If the overlay could not be made
  click-through, the exact Win32 diagnostic follows.
- **The dot turns orange** for the instant the camera sees a pinch, and **green**
  for the two-finger scroll pose — both before the hold-to-act delay. Blue only
  means "a hand is in view"; orange is proof the gesture itself was recognised, so
  a grab instead of a click is a threshold question, not a camera question.
- **Show the dot (self-test)**: draws the dot at the centre of your screen for
  three seconds without needing a hand at all, and writes the verdict on the panel
  (`Test dot shown at 960,540 for 3s (overlay flags ok 0x000800a8) - if you can
  see it the overlay works and the problem is the camera not spotting your hand`).
  That one line separates the two halves of the feature, which is what the button
  is for.
- **Watch one pinch (tell me what happened)** (`r25`): the button to press when the
  camera clearly sees the gesture but nothing gets clicked. You get six seconds to
  pinch once while the panel counts it live (`watching your pinch: 1 seen, 0 clicked,
  4s left`), and then one of exactly three verdicts stays on screen and in the log:
  *I saw no pinch in 6 seconds* (thumb and index never read as meeting — a lighting,
  distance or threshold question, so MEASURE MY HAND), *the camera saw 2 pinch(es)
  but no click ever went out* (the pose is recognised then rejected before it acts —
  put **Pinch hold time** to 0), or *2 pinch(es) and 2 click(s) left JARVIS ->
  <where>*, naming what actually received them. That third verdict is the one that
  found this build's bug: it reported the clicks landing on JARVIS's own fullscreen
  panel instead of the page under the dot.
- **Test the click itself (no camera)** (`r27`): the other half of the feature, which
  no camera test could reach. It sends one synthetic mouse event to the pixel the
  cursor is already standing on — nothing on screen moves, nothing is clicked — and
  reports whether Windows took it: `Windows accepts my clicks - INPUT is 40 bytes and
  Windows took the event`, or the refusal with its error number and what to do about
  it. Say *"test the click"* / *«τεστ κλικ»* for the same answer. This is the button
  that would have found `r27`'s bug in one press (§7.14).
- **Let my gestures click through my panel** (`r25`, on by default): the switch for
  the one thing no threshold can fix. Fullscreen means the HUD covers every pixel, so
  it is marked click-through (Windows still paints it, but hit-testing skips it) and a
  pinch reaches the window behind it. Since `r26` that is decided **by where the
  pointer is**: his typing bar, window buttons and log column stay solid so the mouse
  can still use them, and only the rest of the panel steps aside (§7.14). Un-tick it
  and the panel takes every click back — APPLY does it live, so you can test it with
  one pinch instead of a restart, and **Ctrl+Shift+C** toggles the same thing from the
  keyboard when the mouse is the thing that is locked out.

The pose is read from MediaPipe's 21 tracked landmarks.

What it needs: `pip install mediapipe opencv-python numpy` and a webcam.
MediaPipe's `hand_landmarker.task` model sits next to `jarvis.py` (it also
travels in `JARVISBUND\`). Every import is lazy — with the libraries absent,
JARVIS boots exactly as before, the boot log names the missing packages and the
exact `… -m pip install` command for *that* interpreter, and turning the toggle
on simply prints which package to install. This is a Windows feature (it posts
OS-level mouse input).

`config.json` keys: `hand_tracking` (bool), `hand_sensitivity` (1–10),
`hand_mirror` (bool), `hand_model` (path to the `.task`), `hand_camera` (index),
`hand_dot_size` (24–96), `hand_dot_color` (`#rrggbb`), `hand_dot_persist` (bool),
`hand_pinch_fraction` (0.45–0.92, share of your own reach), `hand_pinch_learn`
(bool), the four gates MEASURE MY HAND writes — `hand_pinch_line`,
`hand_pinch_touch`, `hand_pinch_straight`, `hand_fold_line` (0.20–0.95, how far
the free fingers have to fold into the palm before a hand may grab) — each `0`
when not measured yet, which means "use the learned/assumed value", plus
`hand_conflict` (`"pinch"` by default = the click wins a doubtful pose, `"fist"`
= grabbing wins) and `hand_grab` (bool, off removes window-dragging entirely). New
in `r24`: `hand_scroll` (bool, the two-finger wave), `hand_toolbar` (bool, the big
button bar) and `hand_hold_ms` (0–400, how long a pinch is held before it clicks).
New in `r25`: `hand_click_through` (bool, on by default — lets a pinch reach the window
behind his fullscreen HUD; since `r26` that only applies where the HUD holds nothing,
see §7.14).
New in `r31` (the lying-webcam guards, see §7.18): `hand_stall_reopen_s` (1–15, default
`3.0` — a `read()` blocked longer than this reopens the camera), `hand_dup_reopen_n`
(10–300, default `45` — identical frames in a row that count as a stuck stream),
`hand_max_step_px` (40–1920, default `260` — the most one tick may move the dot, and the
most one fist-drag tick may move a window) and `hand_fist_hold_ms` (0–3000, default `400`
— how long a fist must be held before it may grab).
New in `r33` (the smooth-pointer knobs, see §7.20): `hand_tick_ms` (8–100, default `16` —
how often the dot asks Tk for a window move) and `hud_calm_fps` (2–30, default `12` — how
often his panel's **cheap geometric motion** animates while hand tracking runs; from `r35` this is purely a repaint *rate*
for the full panel — the cheap canvas it used to switch to is gone). From `r38` a repaint is much
cheaper (the static grid + corner brackets are cached and only the moving items are rebuilt). `r38`
briefly raised the calm default to `15`, but a repaint was still paying for ~25 `create_text` items every
frame, so `r39` returned the rate to `12`. `r40` splits the canvas into a fast `"dyn"` motion layer and a
slow `"txt"` layer (`hud_text_fps`, 1–15, default `6`, or the instant his reply/state/size changes), so the
text no longer costs the motion frames. `r40` tried pushing `hud_calm_fps` to `16` on that reasoning, but
16 full rebuilds of the geometric layer a second still cost more than 12 on the user's saturated box, so
**`r41` returns it to `12` and keeps only the text-split win** — a `12` fps motion tick here is still strictly
cheaper than `r39`'s `12` fps *full* repaint, because the text no longer rides every frame. See §7.27 and §7.28. `hand_smooth_ms`'s default came
down to `25`, and `hand_predict_ms` is now `140` and a **ceiling** on a lead measured from
the picture's real age rather than a fixed guess.
New in `r34` (the busy-machine knobs, see §7.21): `hand_yield_busy` (default `true` — let
JARVIS slow his own dot and panel when he measures the machine saturated, so your windows
keep working) and `hand_idle_poll_s` (default `5` — after this many seconds with no hand in
view the model drops to 4 looks a second instead of every frame, and wakes within a quarter
of a second of a hand appearing; `0` keeps it at full speed always).
New in `r35` (see §7.22): `hud_show_log` (default `true` — show the communication-log column
on the right; `false`, the **LOG** button on the bar, or saying "*hide the log*" hands the
whole window to the panel and what JARVIS says still shows as his latest transmission line).
`hand_pinch_reach` from `r21` is gone; if it is still in an old `config.json` it
is simply ignored.


### 7.13 "Browse it for me": JARVIS drives Chrome and shows you live

Say **"open youtube"**, **"google cute cats"** or **"search for ..."** with browser
control on, and JARVIS does the typing and clicking himself in a **dedicated
Chrome profile of his own** — never your real bookmarks or logins — while a
**live preview window** shows exactly what he is doing, frame by frame. Since
`2026-10-06.r25` that window is a window you own: drag it anywhere, make it bigger
or smaller, put it away, and say so instead of reaching for the mouse.

Turn it on with **⚙ SETTINGS → Browser control → "Let JARVIS browse the web for
me"** (tick *Show a live preview window* too), or say **"browser control on"** /
**"browse for me"** and **"stop browsing"** to hand it back. When it is on,
`open` / `search` / `google` commands route through his Chrome; when off (the
default) they open in your normal browser exactly as before.

**Searching *inside* a site** (`2026-10-06.r24`): **"open youtube and search
dogs"**, **"netflix and look for arcane"**, **"search dogs on youtube"** or plain
**"dogs on youtube"** now really do both halves — the page that opens is that
site's *own* results page
(`youtube.com/results?search_query=dogs`), not a Google search about the site.
JARVIS knows the search URLs of YouTube, Google, GitHub, Reddit, Wikipedia,
Netflix, X/Twitter, Amazon, Maps, Spotify and Twitch, and anything that names no
site (or an unknown one) falls back to your `chrome_search_engine`. "open
wikipedia" on its own still just opens wikipedia.

His Chrome also no longer starts on a blank tab: `chrome_start_url`
(⚙ SETTINGS → Browser control, Google by default) is the page the debugging
profile opens on and the page a new tab is asked for, so the preview window shows a
real page from the first second instead of `about:blank`.

How it works: JARVIS launches Chrome with `--remote-debugging-port` and a private
`--user-data-dir` (a folder named `jarvis_chrome`), then speaks the DevTools
protocol over a local WebSocket to navigate, click and capture screenshots. He
uses your machine's installed Chrome; the first time, that window is his sandbox.
If your configured port is already taken by something else, he quietly moves to
the next free one and says so in the log instead of failing.

Because his Chrome is a *real* browser window, JARVIS starts it with flags that
keep it painting while it sits behind the fullscreen HUD
(`--disable-features=CalculateNativeWinOcclusion`,
`--disable-backgrounding-occluded-windows`, `--disable-renderer-backgrounding`),
and every preview frame is captured with `fromSurface=false` — "have Chrome
re-paint the page for me" rather than "give me the GPU surface", which comes back
black for a hidden window. Screenshots are taken on a worker thread and every
DevTools call is serialised, so the preview never eats the reply meant for a
command.

**Seeing it work**: **⚙ SETTINGS → Browser control** has a status line
(`connected on port 9333 - 41 screenshots, 0 failed`, or the exact reason it is
off) and a **Test the browser now** button that applies the tick box, starts
Chrome and opens the preview so you can watch immediately — no voice command
needed. The preview window itself prints an azure line under the picture whenever
a frame could not be grabbed *(amber until `MK 43` — §7.43)*.

Since `2026-10-07.r28` his Chrome does **not** start on its own at boot: browser
control is *armed*, the status line reads `armed - my Chrome opens the first time
you ask me to browse`, and the window appears at the first browse command, at
**Test the browser now**, or at **Try a real search** — which now opens Chrome,
waits for it (up to ten seconds, off the panel's own thread so the window never
freezes) and then runs the search, instead of telling you your test button is not
ready. Arming it this way is deliberate: a window that appears over a panel with
no taskbar button is a panel you cannot get back (see §7.15).

Since `2026-10-06.r27` that status line also says **which page it is driving**:
`connected on port 9333, 1 tab(s), driving https://www.google.com` and
`that tab reports: https://www.google.com/search?q=cats` — the address read back
from the tab itself after every jump, so a search that "did nothing" can be told
apart from a search that happened in a tab you were not looking at. The new
**Try a real search (no talking)** button opens a search of JARVIS's own (no
sentence needed) and prints the answer plus every tab Chrome reported; if more
than one tab exists it says so and names them. Full story in §7.14.

**The browsing window is a real window** (new in `2026-10-06.r25`). It is titled
*JARVIS is browsing* and carries its own bar — **≡ ◉ JARVIS is browsing** is the
drag handle (grab it with the mouse, or with a closed fist while hand tracking is
on), **⤢** cycles small → normal → large, and **✕** puts the picture away while
the browsing itself carries on. It is no longer a fixed thumbnail in a corner:
wherever you leave it, it comes back there, because the position is saved to
`config.json` the moment you drop it.

Say it out loud instead, if you prefer:

| You say | He does |
|---|---|
| **"move the browsing window to the top left"** (also *top right*, *bottom left*, *bottom right*, *the centre*) | Parks the window in that corner, clamped so its bar is always on screen |
| **"make the browsing window bigger"**, **"smaller"**, **"as big as it goes"**, **"normal size"** | Steps or jumps its size — small / normal / large, which are 22 %, 34 % and 48 % of your screen width, so "large" is a real window rather than a thumbnail |
| **"close the browsing window"**, **"hide it"** | Closes the picture; his Chrome keeps loading pages, and **"show the browsing window"** brings it back |
| Greek | «μετακίνησε το παράθυρο περιήγησης πάνω αριστερά», «μεγάλωσε το παράθυρο περιήγησης», «μικρύνε το παράθυρο περιήγησης», «κλείσε το παράθυρο περιήγησης», «δείξε το παράθυρο περιήγησης» |

Same controls in **⚙ SETTINGS → Browser control**: a **Preview size** slider
(small / normal / large) and a **Window spot** row of five corner buttons. Since
`r28` they move a window that exists rather than silently launching one — if his
browser is not up yet they say *"My browsing window is not up yet - press 'Test the
browser now' first"*, and arming browsing at boot no longer starts Chrome behind
your back. The picture is scaled by whole-number subsampling to fit the window, and
a click on it is mapped back through Chrome's own viewport size, so making the
window bigger also makes the pinch more accurate — you are aiming at more of the
page, not at a stretched thumbnail.

If browser control is on and his Chrome still cannot take the command, he now
**tells you**: the reply ends with *"My own browser could not do it (reason), so I
used your normal one."* — no more silently opening your own browser and pretending
he did it. A command said just after you ticked the box waits for Chrome to come
up (up to six seconds, and no time at all once it has clearly failed) rather than
falling back instantly. A Chrome JARVIS himself
launched is closed again when control is switched off or JARVIS exits, because a
leftover window owns the debugging profile and blocks every later attempt.

What it needs: Google Chrome and `pip install websocket-client`. All of it is
lazy and guarded — if Chrome or the library is missing, or the debugging port
won't open, JARVIS logs the reason, falls back to your normal browser instead of
failing the command, and the boot log names the missing package with the exact
`… -m pip install` command for the interpreter you are running.

`config.json` keys: `chrome_control` (bool), `chrome_preview` (bool),
`chrome_path` ("" = auto-find chrome.exe), `chrome_profile_dir`
(`jarvis_chrome`), `chrome_port` (9333), `chrome_search_engine` (the `%s` URL used
when a search names no site), `chrome_start_url`
(`https://www.google.com` — the page his profile opens on, so the preview is never
blank; a bare host like `example.com` gets `https://` put on it), and new in `r25`
the window's own geometry: `preview_scale` (1 small, 2 normal, 3 large) and
`preview_x` / `preview_y` (where you last left it; `-1` means "put it somewhere
sensible on this screen", so a bundle copy that travels between monitors never
resurfaces off-screen).

### 7.14 Where a click actually goes (r25, r26 and r27)

A pinch and a wheel wave both have to *arrive* somewhere, and for a fullscreen
assistant that somewhere was quietly the assistant himself: in fullscreen the HUD is
sized to the whole desktop, so it swallowed every click and every scroll notch. That
is why "pinching does nothing" and "scrolling only moves the dot" were both true at
once. Since `2026-10-06.r25` gesture input is routed in three tiers, in the order you
can actually see them, and the tier used is recorded:

1. **The dot is over his browsing window** → the click goes to the real page through
   Chrome's debugging port at the exact spot being shown (`Input.dispatchMouseEvent`),
   and a wave calls `window.scrollBy` on that page. No window stacking is involved, so
   the picture cannot be in the way of itself.
2. **The dot is over one of JARVIS's own windows** (HUD, Settings, the hand bar) → a
   plain `SendInput` click reaches it, which is what the oversized hand-bar buttons are
   for.
3. **Anything else** → the HUD is marked **click-through** (`WS_EX_TRANSPARENT` on the
   Tk window *and* its `Tk*` frame parent, with `WS_EX_LAYERED` + alpha 255 so it keeps
   painting), Windows' hit-testing skips it, and the click lands on the window under
   the dot. The wheel needs one more step, because Windows hands the wheel to whatever
   it believes is hovered — under a fullscreen panel that is the panel — so the notches
   are `PostMessage`d as `WM_MOUSEWHEEL` straight at the window under the dot
   (`RealChildWindowFromPoint` picks the right child, and that window is found by
   walking the real z-order while skipping JARVIS's own process). `SendInput` stays as
   the last resort for windows that only read genuine input.

### The panel is out of the way only where it holds nothing (`r26`)

Tier 3 had a cost that only showed up with a real mouse: `WS_EX_TRANSPARENT` is
input-device agnostic. Windows cannot tell a hand-driven click from a click you make
with the mouse, so the panel that let your pinch through also let **your** click
through — and clicking the typing box pressed whatever sat behind it, which on a
desktop is the taskbar. Since `r26` the panel is not permanently transparent; it is
decided **twelve times a second from where the pointer actually is**:

- pointer over the **bottom bar** (typing box, TRANSMIT, MIC, VOICE, IMG, SCR,
  SETTINGS) → solid, so both the mouse and a pinch reach it;
- pointer over the **top-right window buttons** (✕ — ⛶) → solid;
- pointer over the **log column** → solid, so you can still read, select and scroll
  what he printed;
- pointer anywhere else on the panel (the animated canvas) → click-through, so a
  pinch reaches the window behind, exactly as in `r25`.

The gestures themselves force the decision at their own spot the instant they fire,
so a pinch does not have to wait for the next tick. Putting the panel *back* is
immediate; taking it *out* again waits 0.25 s (`THROUGH_BACK_S`) after the pointer
leaves a control, because crossing the edge of a bar must not strobe the window
styles. When hand tracking is stopped — or you say *"click through off"* — the panel
is solid everywhere: with no gestures behind it, a transparent panel would just be a
panel the mouse cannot use.

Three ways to say "my panel is in the way" / "put it back", all live immediately:
the **⚙ SETTINGS** checkbox, the words **"click through on" / "click through off"**,
and **Ctrl+Shift+C** — the keyboard one exists because a panel that lets clicks past
it is by definition a panel the mouse cannot click, and you need one route that does
not go through the mouse. The hand status line now always names the rule in force:
`panel: solid under its own buttons, out of the way everywhere else`, or
`panel: solid everywhere, my gestures stop at it`.

Nothing fails silently any more. The status line under **⚙ SETTINGS → Hand tracking**
now carries the route of the last gesture — `last pinch went to: my Chrome page at
683,350`, `last wave went to: my Chrome page moved 120 px`,
`last wave went to: nothing under the dot took the wheel` — plus
`panel click-through: ok 0x…` (or the exact Win32 reason it was refused, `rejected
on 0x…` / `error …`) whenever the panel is not in the state you left it. The first
click that passes through the panel is also announced in the log: *"That pinch went
past my panel and into <window name>."* And **Watch one pinch** (§7.12) turns one
deliberate pinch into one of three verdicts, which separates "the camera never saw
it" from "a gate rejected it" from "it clicked the wrong window".

Two switches, both live the moment you press APPLY:

- **Let my gestures click through my panel** (on by default): un-tick it and the HUD
  takes its clicks back everywhere, so gestures hit JARVIS's own buttons and nothing
  behind them. Ticked, the rule is the pointer-zone one above — out of the way except
  under his own controls. While tracking runs this is re-asserted about twelve times a
  second, because Tk restores its window styles whenever it re-maps the window
  (toggling fullscreen does exactly that) — and a pass-through that quietly stopped
  working is a pinch that clicks nothing again.
- **Say it**: *"click through on"*, *"click through off"*, *"out of the way"*,
  *"watch one pinch"* / *"test the pinch"* — in Greek «κάνε τα κλικ να περνούν μέσα από
  το πάνελ» and «παρακολούθησε ένα τσίμπημα» / «τεστ τσιμπήματος». **Ctrl+Shift+C**
  toggles the same switch from the keyboard.

One consequence worth knowing: a pinch aimed at his typing box, his window buttons or
his log lands on them, because that is where the mouse lands too — the route line says
`last pinch went to: my own panel - where the pointer sits it stays clickable on
purpose`. Move the dot a hand-width to the left, over the canvas, and the same pinch
goes through to the window behind. To make every pixel of the panel take the click
again, un-tick the switch or say *"click through off"*.

### Seven builds of pinching, one wrong number (`r27`)

Everything above is about *where* a click goes. `r27` found out why, for the whole
life of the feature, a good number of those clicks went nowhere at all: the
`INPUT` structure `SendInput` was being handed was padded to 112 bytes, and 64-bit
Windows accepts exactly 40. Every synthetic click and every `SendInput` wheel notch
was therefore **rejected on the spot** — return value 0, `GetLastError() = 87`
(`ERROR_INVALID_PARAMETER`) — and the code threw that answer away and reported
success anyway. That is why the pinch could look perfectly classified, print a
route, and still not press a button, and why five rounds of threshold tuning
(`r22`–`r26`) never fixed it: the maths was never the problem, the delivery was.

What changed:

- the struct now carries the real `MOUSEINPUT` / `KEYBDINPUT` / `HARDWAREINPUT`
  union, is checked against the native size when it is built, and refuses to be
  used if it does not match;
- `_win_click` / `_win_scroll` check `SendInput`'s return value **per event** and
  return `False` when Windows says no, so "clicked" is no longer a lie;
- the reason is kept and shown: the hand status line gained
  `clicks: Windows takes them (40-byte INPUT)` — or, when it does not work,
  `clicks: Windows refused my last event - the click refused by Windows (error 87)`;
- **Test the click itself (no camera)** — in **⚙ SETTINGS → Hand tracking**, or say
  *"test the click"* / *«τεστ κλικ»* — sends one synthetic mouse event to the pixel
  the cursor is already on. Nothing on screen moves, so it is safe to press at any
  moment, and it answers the one question the camera tests could not: can a click
  leave this process on this machine at all? If Windows refuses, the message names
  the two usual causes (a program that owns the mouse, or JARVIS running as
  administrator next to a window that is not);
- **Watch one pinch** now quotes that same line when it sees pinches but no clicks,
  so the two halves of the fault — the gate rejecting the pose, the OS rejecting the
  input — are never confused again.

### The browsing window stays on google (`r27`)

Two separate faults made *"open google and search for cats"* end on a google
homepage, and both are now fixed and reported:

- **The words were lost.** `split_site_search` only recognised the exact connectors
  I had thought of, so *"open google and **look up** cats"*, *"youtube **to find**
  lofi beats"*, *"reddit **searching for** clips"* or *"cats on youtube"* matched
  none of them: JARVIS found the site, opened its homepage, and said he was
  searching. `site_and_topic()` now tries the exact phrases first and then reads any
  wording that names a known site plus something to look for on it.
- **The tab was not the one you were looking at.** JARVIS binds one Chrome page
  target per connection, and with a restored session or a second window the tab it
  drove was not always the tab on screen — so the search happened out of sight while
  the visible window sat on the start page. `navigate()` now raises the tab it just
  drove (`Page.bringToFront`, which activates that tab and its window), re-selects
  the tab it was already driving before falling back to the one showing the start
  page, and skips `about:blank` / internal `chrome://` targets that used to win the
  listing.
- **Neither failure is silent.** The tab's own address is read back after every jump
  (`location.href`) and shown: the Browser control status line gained
  `connected on port 9333, 1 tab(s), driving …` and `that tab reports:
  https://www.google.com/search?q=cats`, and the log prints `Browser: <address>`. If
  the tab still shows something else, the status says
  `the tab I drive still shows …` and the log names every tab Chrome reported.
- **Try a real search (no talking)** — new in **⚙ SETTINGS → Browser control** —
  opens a search of JARVIS's own without you having to say a sentence, then reports
  the address the driven tab gives back and, if there is more than one tab, all of
  their addresses. It is the quickest way to tell a lost-word fault from a
  wrong-tab fault, and it works with the microphone off.

### 7.15 When JARVIS seems to have closed (`r28`)

*"The moment chrome opens jarvis closes — he is still open but I have to restart
him, and when I restart, chrome opens again."* He was not closing. The HUD is a
borderless window (`overrideredirect`), and Windows gives a borderless window **no
taskbar button and no Alt+Tab entry**. So the instant another program took the
foreground — his own Chrome, which `r27` and earlier opened automatically at
start-up — the panel was covered with **nothing left to raise it**: every recovery
route he had (the SETTINGS button, Ctrl+Shift+C, the minimise/restore icon) needs
the panel to be reachable first. A restart was the only way back, and the restart
opened Chrome again, which is the loop you noticed.

Three things changed in `2026-10-07.r28`:

- **The panel now has a taskbar button.** JARVIS forces `WS_EX_APPWINDOW` onto his
  own top-level window (and clears `WS_EX_TOOLWINDOW`, the bit that hides a window
  from both the taskbar and Alt+Tab), then nudges the shell with a
  frame-less `SetWindowPos` so the button appears *now* rather than the next time
  the window is shown. Click that button any time a program is on top of him. The
  blue dot overlay keeps its tool-window style on purpose — it is the panel that
  needs to be findable, not the cursor.
- **The button is re-asserted, not applied once.** Tk puts its own window styles
  back every time it re-maps the panel (toggling fullscreen does exactly that), and
  a taskbar button that quietly disappeared is the same bug wearing a hat. So the
  styles are re-applied on restore and about every three seconds while he runs.
- **Chrome no longer opens at start-up.** Browser control is now **armed** at boot:
  the tick box, the status line and every `open` / `search` command behave exactly
  as before, but his window appears the first time you actually ask him to browse —
  and when it does, he raises himself back in front of it and tells you, in the log,
  how to get him back.

### Saying "come back"

Voice is the escape route that works while the panel is covered, because listening
does not need window focus. Say **"come back"** (also *"show yourself"*, *"where
did you go"*, *"where are you"*, *"bring yourself back"*, *"raise your window"*,
*"I can't see you"*), or **«έλα πίσω»**, **«φανερώσου»**, **«είσαι εκεί»**,
**«δεν σε βλέπω»** in Greek. He lifts his panel above whatever is in front of it,
gives the typing box the keyboard, and answers with the honest verdict:

> *I am still here — nothing closed, my window was only behind yours. I am in front
> of you now. my panel: on the taskbar — click it if a window covers me.*

If Windows refuses the style (some shell themes and kiosk policies do), that same
line says so instead of pretending: `my panel: Windows would not give me a taskbar
button (rejected on 0x… (0x00000000)) - say 'come back' to raise me`. You can also
turn the whole thing off again with `click through off` / `click through on` (§7.14)
— those are about the *mouse* reaching the panel, not about finding it, so they do
not clash.

The same verdict is printed in two places you will look at anyway: the **⚙ SETTINGS
→ Browser control** status line (both while armed and while connected, since his
Chrome is the window that covers you) and the log line he writes the moment his
Chrome comes up.

`config.json` gained no keys for this: it is window styling, not a preference. What
you can turn off is browser control itself — un-tick **Let JARVIS browse the web for
me** and nothing of his ever opens over your desktop.

### 7.16 The click that closed him (`r29`)

*"the moment i click on jarvis he closes."* Three different faults produced that one
sentence, and `2026-10-07.r29` separates them, because each needed its own fix:

1. **One press ended him.** The cross and `Escape` both quit JARVIS immediately, and
   `r26` deliberately keeps the **top-right corner solid to the mouse** so the window
   buttons can be clicked at all. A click that drifted, or a pinch aimed near those
   buttons, was therefore a quit command. Both now need **two deliberate presses
   inside six seconds**: the first turns the cross amber and says
   *"That button closes me for good. Press the cross again within six seconds if you
   really mean it, or just keep working - I will forget it."*, and the second really
   shuts him down. `Escape` armed the same arrangement — and that half of the fix is
   what caused the next complaint, so `r30` took the key away again; see 7.17.
2. **His own taskbar button hid him.** That is `r28`'s side effect: a taskbar button
   is a *minimise* control, and a borderless window has no title bar to click to get
   it back — so clicking him in the taskbar made the panel disappear and left nothing
   to raise it, which looks exactly like closing. Unless JARVIS hid himself on
   purpose, an accidental hide is now **undone on the spot**: the panel's `<Unmap>`
   event and a check about twice a second both run the same guard, he restores
   himself, counts it, and tells you what happened —
   *Something just hid my panel (that is what clicking my taskbar button does to a
   window with no title bar). I brought myself back - turn the tick box 'Bring myself
   back if something hides me' off if you want the opposite. (2 time(s) now)*.
   Verified on this machine by posting the same `SC_MINIMIZE` the taskbar sends: three
   clicks in a row, three automatic returns, nothing crashed.
   - **⚙ SETTINGS → "Bring myself back if something hides me"** (Greek
     «Επισω αν κατι με κρυψει», on by default) is the switch; say *"stay visible"* /
     *"let them hide you"* («μείνε φανερός») to flip it without opening anything.
     `config.json` gained `"hud_stay_visible"`.
   - **A guard that never gives up just makes the panel jump about.** If six restore
     attempts in a row leave him hidden, he stops, says so, and ticks the box off for
     you, rather than fighting the shell forever.
   - **Check that a click cannot hide me** — a button in ⚙ SETTINGS — puts his panel
     out of sight the way a taskbar click does and reports a second later whether he
     came back by himself: `visibility test: guard works: my panel was out of sight
     and I came back by myself (…)`. The status line above it always states the
     current arrangement and is refreshed while the panel is open.
3. **A deliberate hide had no mouse route back.** The `—` button is supposed to tuck
   JARVIS away, but a withdrawn borderless window has no taskbar button, no Alt+Tab
   entry and nothing to click, so "away" became "restart me". Now `—` **leaves a chip
   on screen**: a small always-on-top **"JARVIS - click"** in the bottom-right corner,
   away from the taskbar. Click or pinch it and the panel returns exactly where you
   left it; saying *"come back"* still works too; «κρύψου» hides and «έλα πίσω»
   returns.

**Why the hide is done by geometry and not by the window system.** Every way to hide
this window was timed on your machine again for this build, and the results are not
equal:

| Primitive | Measured result on this box (build `r29`) |
|---|---|
| `ShowWindow(SW_MINIMIZE)` on the panel's own frame, from Python | **the process dies** — every run of it (`0xC0000409`, `PyEval_RestoreThread: … the current Python thread state is NULL`) |
| Tk `iconify()` while the panel is still borderless | refused outright: `TclError: can't iconify ".": override-redirect flag is set` |
| Tk `iconify()` after first taking the frame off | returns in 0.02 s, but the size and the topmost arrangement are then Tk's business, not mine |
| Tk `withdraw()` | 0.015 s with nothing watching, and it does not stay hidden *at all* once the visibility guard runs — three tries, three instant returns |
| **geometry parking** (move off-screen at 1×1, restore the saved size) | **10 park/restore cycles in under a millisecond**, and JARVIS keeps his own size and place |

So `r29` never asks Windows to minimise his panel and never lets Tk decide his window
state: "away" means parked, and Tk's own `deiconify` is used only when *the shell*
minimised him. There is no `ShowWindow` call anywhere in `jarvis.py` now, and the test
suite fails the build if one comes back.

One more thing that could read as "he closed": the log was a Tk text widget that grew
forever. A day-long session plus the guard's own lines was enough to make the panel
drag, so it now keeps the last 600 lines and drops what has already scrolled off.

The boot log states all three rules once, before any click tests them (the third one
is the line `r30` rewrote — see 7.17):
`my panel: on the taskbar - click it if a window covers me | visibility: a click
cannot hide me, I come back by myself | closing: two presses of the cross - the Escape
key only cancels, it cannot close me`.

### 7.17 He kept closing himself (`r30`)

*"Jarvis launches and closes all the time."* `r29` had just made it impossible for a
click to end him, so the suspect list was short — and the answer was the fix itself.

**What was actually happening.** `r29` bound `<Escape>` on the root window to *arm* a
close, on the theory that two presses are hard to do by accident. They are not. His
panel is **fullscreen and forces the keyboard focus into its own entry box**, so every
`Escape` pressed anywhere on that machine arrives at JARVIS: dismissing the Windows
dictation bar, backing out of a dialog that opened behind him, cancelling a
right-click menu. Two reflex taps 2.8 s apart, and he was gone. The instrumented run
that caught it printed the whole chain twice:

```
root.bind("<Escape>") -> _arm_close -> _on_close -> shutdown_app -> root.destroy
[ 12.4s] SHUTDOWN REQUESTED
[ 15.2s] SHUTDOWN REQUESTED
[ 17.0s] mainloop RETURNED
```

The process then exited with **code 0**, which is why nothing looked like a crash: no
traceback, no event-log entry, no faulting module. A clean exit is a *deliberate*
`root.destroy()`, so the only way to find the caller is to wrap `shutdown_app` and
print a stack — guessing from the exit code alone sends you to the wrong place.

**The rule now: the keyboard is not a quit button.**

| What you do | What `r30` does |
|---|---|
| Press `Escape` | Cancels. Clears what you were typing, forgets a close you had armed, and shuts nothing down |
| Press `Escape` twice | Still nothing — the second press cancels the first |
| Press the cross once | Amber, plus *"The cross closes me for good. Press the cross again within six seconds…"* |
| Press the cross twice within 6 s | Really closes, and the log says **why**: `closing because: a second press of the cross, 3 seconds after the first` |
| Say *"jarvis goodbye"* | Closes. A bare *"bye"* overheard by the mic no longer does — see below |

- **⚙ SETTINGS → "Let the Escape key close me (needs two presses)"** (Greek
  «Το Escape να με κλείνει (δύο πατήματα)», **off by default**) gives the key back to
  anyone who wants it, and `config.json` gained `"escape_closes": false`. Say *"let the
  escape key close me"* / *"escape key never closes me"* («το escape να με κλείνει» /
  «μην κλείνεις με το escape») instead of opening the panel. Even ticked, it still needs
  two presses inside six seconds.
- **The status line under that box says which rule is in force**, and refreshes while the
  panel is open: `closing: two presses of the cross - the Escape key only cancels, it
  cannot close me`.
- **A spoken goodbye needs his name.** The microphone hears *"bye"* in ordinary
  conversation constantly, and a mis-heard word used to be enough to end the session. A
  quit that arrives **without** the wake word is now dropped and written down instead:
  `(ignored - saying goodbye without calling me first does not close me: say "jarvis
  goodbye")`.
- **He can only say goodbye once.** `shutdown_app()` was not idempotent, so the two
  Escape presses above queued two shutdowns and he spoke *"Powering down. Goodbye."*
  twice while tearing down twice. It now ignores the second request and logs
  `I was already powering down, so <that> did nothing extra.`
- **Every close names its trigger.** `shutdown_app(reason)` writes the reason to the log
  before anything disappears, so the next "he closed himself" is answerable from the
  panel instead of from a debugger.

**Verified on this machine, with his own `config.json`.** A real fullscreen panel under
Thonny's Python, then 20 real `<Escape>` key events fired at it:

```
[   1.3s] fullscreen=True
[   5.3s] sending 20 real <Escape> presses at the panel
[   6.6s] storm done: shutting_down=False armed=0.0 mapped=1
[  13.3s] VERDICT alive=True shutdowns=0
```

Plus 46 stub-level checks and 38 real-Tk checks covering: the storm above, `Escape`
disarming an armed cross (cross back to red, still running), two cross presses still
closing with the reason in the log, the double goodbye being refused, `escape_closes:
true` restoring the two-press quit, and the SETTINGS tick box writing through to
`config.json` in both directions.

### 7.18 The dot that froze, then teleported — and the windows it dragged (`r31`)

*"For the first 10 seconds of hand tracking it wouldn't move the dot. Clicking worked
ok but look at how much the windows were moving for no reason!!"* — with a 59 s screen
recording. Both halves of that complaint are **one bug wearing two costumes**, and
neither was in the gesture code.

**Measured from the recording** (25 fps, 1920×1080, and his own COMMUNICATION LOG on
screen as the clock):

| Video time | What the dot did | What the log said |
|---|---|---|
| 15.2 → 21.9 s | Frozen at exactly 960,539 — screen centre | *(nothing yet: the camera had not opened)* |
| 21.9 → 26.0 s | Gone | hand bar remapping itself |
| 26.0 → 41.1 s | Frozen at 1861,998 for **15 seconds** | *"I can see your hand — the dot now follows your palm"* (17:18:08) |
| 41.2 → 47.2 s | Teleports of up to **443 px in 40 ms** — faster than any human hand | — |
| ~47.5 s | Pinch → clicked SETTINGS (the panel is open 48–53 s) | pinch at 17:18:10 |

Launch was 17:17:49, hand tracking switched on at 17:18:00, first hand at 17:18:08:
**19 seconds** from launch to a moving dot, of which 11 were JARVIS warming up his
voice and microphone *before* anybody opened the camera.

**The mechanism: the webcam stream lies.** A laptop camera does one of two things when
it is unhappy, and both look exactly like a broken gesture:

1. `cap.read()` **blocks for seconds**, then hands over every queued frame at once. The
   dot stands still (nothing new arrived) and then replays the past in one jump — the
   443 px teleports. A fist misread inside that burst grabbed a window and yanked it
   across the screen by the same jump: *"windows moving for no reason"*.
2. The driver **repeats the last picture forever**. Detections keep succeeding on a
   stale frame, so the log cheerfully reports *"I can see your hand"* while the dot is
   welded to one pixel — the 15-second freeze at 1861,998.

There was no watchdog: nothing noticed a stream that had stopped being a stream.

**What `r31` does about it.**

| Problem | Fix |
|---|---|
| 11 s before the camera even opens | Hand tracking now starts **first** in `boot()`, before the TTS warm-up and the microphone. The camera opens while the UI thread is still idle |
| A read that blocks for seconds | A stream watchdog times every `read()`. Blocked longer than `hand_stall_reopen_s` (**3.0 s**) → the camera is released and reopened, and the log says so: *"The camera froze for 4.2 s and then sent a burst of old frames - I dropped the backlog so the dot sweeps to your hand instead of teleporting."* |
| The burst itself | The 0.6 s of frames after a freeze are **dropped** (they are history, not the present), and any single tick may move the dot at most `hand_max_step_px` (**260 px**) — a burst now reads as a very fast sweep instead of a teleport |
| A driver repeating one frame | Each frame is shrunk to 64×36 grey and compared with the previous one. `hand_dup_reopen_n` (**45**) identical frames in a row = a stuck stream → reopen: *"The camera sent the same picture 45 times in a row - that is a stuck stream, not a still hand, so I reopened it."* |
| Windows dragged by a misread fist | A fist must be held for `hand_fist_hold_ms` (**400 ms**) before it may grab anything, and the drag itself is clamped to one `hand_max_step_px` step per tick. A one-frame fist misfire can no longer take hold of a window at all |
| The dot lied about being alive | Until the camera has really seen a hand the dot is a **hollow grey ring**; the first genuine sample turns it solid blue. A frozen grey ring now means *"no hand yet"*, not *"tracking is broken"* |

**Knobs and diagnostics** (⚙ SETTINGS → Hand tracking, all persisted to `config.json`):

- **`px per tick (burst brake)`** — `hand_max_step_px`, 40…900, default 260. Lower = the
  dot can never jump, higher = it keeps up with a fast hand on a laggy camera.
- **`ms before a fist may grab`** — `hand_fist_hold_ms`, 0…1500, default 400. Set 0 to
  get the old instant grab back.
- **The camera health line**, refreshed every 2 s while the panel is open:
  `camera: following your hand | stream 29 fps, detect 21 fps (DirectShow)` and beneath
  it `freezes 2 (last 4.2s), repeats 118, reopens 1`. That is the difference between
  *"my webcam is stuck"* and *"JARVIS is broken"*, readable without a debugger.
  *(r32 measured this counter and found it was lying — an unmoving room and a stuck driver
  look identical at pixel level, so the counter is now **echoes** and the reopen only fires
  on a read that never waited. See §7.19; that rebuild is what the "still lagging" report
  turned out to be.)*
- **`Test the dot (watch it 6s)`** — wave an open palm and it names the shape of the
  failure: no hand reached the camera / the hand arrived but the stream was stuck (and
  how many times it was reopened) / the stream looked healthy so wave bigger / tracking
  is live and the dot moved N px with you.

**Verified on this machine.** 55 stub-level checks (watchdog needles, reopen success and
failure, brake maths, hold gate, knob clamping and NaN-safety, boot order, hollow→solid
dot, every dot-watch verdict) plus a 24-check real-Tk pass with a real window and no
camera: hollow dot drawn with no blue fill, first fake hand turning it solid blue and
moving it off its park, three real ticks moving the dot **≤ 200 px** with the brake at
120, the dot hiding when the hand goes, a fist under 400 ms grabbing **nothing** while a
held fist grabs the panel and drags it **≤ 121 px** in one tick, both new sliders present
in SETTINGS, and APPLY writing 150/800 through to `config.json` and back into the brake
and the hold gate.

### 7.19 "Still lagging like crazy" — the pointer got its own thread (`r32`)

*"still lagging like crazy"*, three builds after the dot first moved. r31 had proved the
camera lies, so the honest answer was to **measure the pointer's whole pipeline** instead
of arguing about it. Two threads, one picture slot, and a stopwatch at every stage:

| What was measured (this machine, the same webcam and the same model) | One thread (r31) | Two threads (r32) |
|---|---|---|
| Samples the dot gets when a hand is in frame | 13.5 /s | **28.1 /s** |
| Age of the picture under the dot when it moves | 130 ms | **1-2 ms** median |
| Cost of opening the camera | ~2.7 s | ~2.9 s, on its own thread |
| Cost of `import mediapipe` | 2.2-3.0 s — paid *before* the dot exists | paid on the thread that shows the window |

**Why one thread cannot be smooth.** r31 read the camera and ran MediaPipe in the same
loop, so every frame MediaPipe spent ~35 ms on bought the driver a ticket to pile up: the
next `read()` returned a picture two generations old. A camera delivering 31 frames a
second still moved the dot 13 times a second, each one late. In r32 `_grab_loop` owns the
camera and overwrites **one** slot (`_frame_slot`) as fast as the driver answers;
`_detect_loop` owns MediaPipe, takes only a fresher stamp, throws away anything older than
`hand_stale_drop_ms`, and never queues. Losing a frame is the right behaviour for a
pointer — only the newest position matters.

**The camera is what caps the dot, not MediaPipe.** In a dim room this webcam stretches
its shutter to 1/8 s and hands over **7.8 frames a second at any resolution**; no amount of
clever code can point with a 7 Hz picture. So `_open_camera` now *measures* before it
chooses: it reads the auto-exposure rate, forces a short shutter (`hand_exposure`, the
same values Windows itself uses) and measures again, and keeps the forced shutter only if
it buys 1.25× the frames **and** the picture is not too dark (`_too_dark`, an absolute
brightness floor plus a relative one that does not fire when auto-exposure had already
blown the scene out). The choice is written into the health line, so "320x240 at
DirectShow, forced -6 shutter" is a fact you can read out loud rather than a guess I made.

**And the cure was worse than the disease.** r31's stuck-stream watchdog counted *identical
pictures* — measured here, that premise is false. With the webcam aimed at an unmoving
room, 89 of 90 frames came back **byte-identical** while `read()` still waited the full
31 ms for each one: a still scene and a lying driver look exactly the same at the pixel
level. So the watchdog called a healthy camera stuck, reopened it, and each reopen is a
two-second freeze — every two seconds, forever. Holding your hand still to click, or
simply not moving, killed the dot mid-gesture. r32 counts what actually proves the driver
is lying: **a read that returned without waiting for a new frame at all** (under a quarter
of the measured frame period). That gets the reopen; an unmoving room gets a heartbeat.
`freezes 0, echoes 0, reopens 0` is what the line says now.

**The dot moves by time, not by frame.** Smoothing uses a time constant
(`hand_smooth_ms`) so the same glide feels the same at 7 fps and at 30 fps, and
`hand_predict_ms` lets it reach a little ahead of the last measured position with a hard
cap, because pointer *lag* is mostly the delay between your hand and the picture, not the
distance. *(`r33` later found this sentence right and the numbers wrong: the cap r32 shipped
with sat far below the real age of the picture, so the dot kept trailing. See §7.20.)*

**Knobs and diagnostics** (⚙ SETTINGS → Hand tracking):

| Label | Key | Default | What it does |
|---|---|---|---|
| Force a fast shutter (needs APPLY, not OK) | `hand_manual_exposure` | off | Skips the negotiation and pins the shutter at `hand_exposure` |
| Shutter step | `hand_exposure` | -6 | Windows exposure step; smaller number = longer shutter |
| Slowest camera I accept | `hand_min_fps` | 20 | Below this the shutter is forced and the size dropped to 320x240. Since `MK 45` the floor is **clamped to what the camera was asked for**, so a 12-look config no longer probes the shutter for 20 fps it never wanted *(§7.36)* |
| Capture width | `hand_capture_w` | 320 | 320/480/640/960/1280; smaller = more frames |
| Stale picture drop (ms) | `hand_stale_drop_ms` | 120 | Frames older than this are thrown away, not drawn |
| Pointer glide (ms) | `hand_smooth_ms` | 35 | Time constant of the dot's smoothing *(r33: 25, §7.20)* |
| Reach ahead (ms) | `hand_predict_ms` | 25 | Bounded prediction; 0 turns it off *(r33: this became a **ceiling** on an automatic lead, default 140, §7.20)* |
| Echo frames before reopening | `hand_dup_reopen_n` | 60 | How many instantly-returned pictures make a stream stuck |
| Idle model poll (s) | `hand_idle_poll_s` | 5 | Seconds with no hand in view before the model drops to 4 looks a second; `0` = always full speed *(r34, §7.21)* |
| Yield when the machine is busy | `hand_yield_busy` | on | Slow JARVIS's own dot and panel when he measures the machine saturated, so your windows keep working *(r34, §7.21)*; since `r37` the yield also steps the **model look rate** down *(§7.24)* |
| Model looks a second | `hand_detect_fps` | 12 | Hard ceiling on how many times a second MediaPipe runs while it follows a hand — the biggest CPU cost, so lowering this quiets a hot laptop (the dot still glides); `0` = look at every camera frame *(r37, §7.24; `MK 45` halved the default 20 → 12, §7.36)* |
| Camera frames I ask for | `hand_camera_fps` | 0 | What the webcam is *told* to send. **0 = follow my model rate** (`looks × 1.5`, floored 8, capped 30 — 12 looks ⇒ 18 fps), which is the cheap answer; a fixed number overrides it and needs APPLY, which reopens the camera *(new in `MK 45`, §7.36)* |

Plus two buttons that answer instead of guessing:

- **`Measure my camera`** — reports `measured DirectShow at 320x240: 31.1 fps, 32 ms a
  frame, brightness 17 | VERDICT: ...`. With tracking off it opens the camera itself and
  tries the forced shutter, printing `with a forced shutter (-6): 31.2 fps, 32 ms,
  brightness 17 -> no help, left on auto`. It never touches your saved settings.
- **`Why is the dot slow?`** — the live health line plus a verdict that names the one stage
  costing the smoothness: the camera (`the camera only gives 8 fps`), the detector, the
  buffer (`frames arrive on time but sit around 140 ms`), the driver (`the stream froze N
  time(s) and echoed M frame(s)`), *his own waste* (`MK 45`: `the camera is told to send 30
  frames a second but the hand model only ever looks 12 times, so about 18 of them a second
  are read, converted and thrown away for nothing — set 'Camera frames I ask for' to 0 … then
  APPLY`), or *nothing* (`that is a smooth pointer — the 'Reach ahead' and 'Pointer glide'
  sliders are what to move`).

**Verified on this machine.** 136 stub-level checks (the rate probe with a bounded warm-up
so auto-exposure convergence is not timed as frame rate, shutter-keep/shutter-drop/dark-
picture branches, a camera that ignores exposure writes, width clamping, the two threads
handing over one slot, a stale frame dropped, an echoing stream reopened and capped at 4
reopens, an unmoving room **not** reopened, a still hand not counted, the heartbeat
reaching the dot through a stuck stream, a reopen replaying the proven shutter without
re-measuring, every knob clamped NaN-safe) and a 43-check real-Tk pass against the real
webcam and the real model: panel builds all seven rows, `Measure my camera` answers with a
VERDICT, `start()` live in 2.9-3.1 s, `delivers 30 fps, dot gets 7-8 fps` with nobody in
front of the camera (the heartbeat) and 25-30 fps once a hand moves, picture age median
1-2 ms and `freezes 0, echoes 0, reopens 0`, the overlay window really
mapped and really moved, APPLY writing 640/90 through and bouncing the capture to
`640x480 at DirectShow`, and both threads ending cleanly. No test ever wrote to your real
`config.json`.

### 7.20 "Still not" — the wait was JARVIS's own HUD repaint (`r33`)

*"still not"*. Fourth lag report. r32 had already proven the camera and MediaPipe were doing
their jobs, so instead of tuning sliders I timed the two stages nobody had ever looked at:
how often the dot's window actually gets moved, and how old the picture is when it arrives.

**The first answer was wrong, and the measurement caught it.** My first round of r33 said
"the tick is late because `after(33)` is a request, not a timer", so I moved the dot to a
16 ms tick and throttled the HUD to 12 repaints a second. Then I re-measured that build on
the real camera with MediaPipe saturated, and the dot had *not* got its thread back:

| HUD condition, same machine, real camera (~30 fps), 16 ms tick asked | dot's window moved | tick median | tick p90 |
|---|---|---|---|
| 12 repaints a second of the **full** canvas (r33 first round) | **18/s** | 31.6 ms | 66.7 ms |
| no repaints at all (the ceiling) | 32/s | 16.9 ms | 17.7 ms |
| **12 plain repaints a second — what ships** | **32/s** | 17.4 ms | 23.0 ms |
| **30 plain repaints a second** | **30/s** | 17.8 ms | 22.2 ms |

18 moves a second is *worse* than r32, so throttling the repaint count had bought nothing.
The cost was not in how often the HUD painted but in **what one paint is**: `_draw_hud`
deletes every canvas item and re-creates about 214 of them — grid, corner brackets, three
rings, dashed arcs, 48 tick marks, glow layers, a 24-bar equalizer with a ghost row, the
full stats block. One of those paints is long enough that Tk answers the dot's `after(16)`
late on every pass, and 12 of them a second is enough to keep it late continuously. A real
tick that runs 31.6 ms with a 66.7 ms worst gap while a new picture arrives every 33 ms is
exactly the "not smooth" feeling, and no amount of tick-period tuning can fix it.

**So the HUD steps aside while he is watching your hand — by painting less often, not less.**
The r33 fix was a *cheaper* canvas: while `app.hand.running` it drew a plain version (no grid,
one ring instead of three, 12 tick marks instead of 48, no glow, no ghost row, compact stats) —
**37 canvas items instead of 214**, which is what pulled the dot's worst gap back under 23 ms.
The user did not want that: he called it the "budget version" and asked for it gone, because his
real panel kept "switching" into it the moment a hand appeared. **r35 deletes the plain canvas
entirely** — there is exactly one `_draw_hud`, always the full one, and no flag picks a cheap
look. The starvation it cured is now handled two ways that never change what the panel *is*:
`hud_calm_fps` makes the full panel simply **repaint less often** while tracking (same pixels,
fewer of them — set it to 2 and the decoration nearly stops while the dot stays fluid), and the
r34 yield lowers that rate another half or quarter when the machine is genuinely saturated. The
cost is honest: a 12 fps repaint of the full canvas still competes with the dot, so if the
pointer feels coarse while tracking, drop `hud_calm_fps` — that slows the decoration, not the
hand. Still in r33 from the first round and kept because they are correct on their own merits:
the 16 ms tick (`hand_tick_ms`, 8-100), the time-gated
slow duties (lift every 0.5 s, click-through sync every 0.08 s, toolbar every 1 s), the
`_place` geometry dedup that stops paying for a Tk window move the dot would not have made,
and `hand_predict_ms` as the **ceiling** on an adaptive `_lead()` that aims by the *measured*
age of the picture instead of a 25 ms guess.

**He counts the two things I had been conflating.** "The tick ran" and "the window moved"
are not the same number, and the reports used to say them interchangeably. `_note_move()`
stamps every `geometry()` Tk actually paid for, `_move_rate()` turns that ring into moves
per second, and every report now prints both:

```
dot moves 11 ms after the light (worst 22)
  camera->detector 2 ms, MediaPipe 27 ms, waiting for a tick 0 ms
  the dot's window moved 32 times a second; my tick ran 59 (asked every 16 ms,
  really 17 ms, worst 18 ms)
```

`Why is the dot slow?` keys its verdict on the tick's *worst gap* against the picture period,
because that is what the table above says the disease is: **`the pictures are ready but my
tick's worst gap is 66 ms while a new picture arrives every 33 ms, so the wait is in JARVIS's
own window painting, not in your camera`**, and when the detector delivers more samples a
second than the window moves it says **`the loss is in my own window, not in your camera`**.
The settings row is renamed to say what it does now: *"my panel's frames per second (I also
draw it plainly while tracking)"*.

**What I ruled out, because measuring it was cheaper than being wrong twice.** The camera
will not do 60 fps here: asking for it and reading the property back says 60, timing the
reads says **31.17 fps** through DirectShow *and* MSMF. MediaPipe costs a flat ~27 ms median
(min 24.2, p90 29.8, max 34.9) and 240, 320 and 480 px land within a millisecond of each
other, so smaller pictures buy nothing — `cv2.resize` is 0.01 ms and the convert plus
`mp.Image` 0.26 ms; the model is the whole cost. `winmm.timeBeginPeriod(1)`, the classic
Windows fix for coarse timers, made no measurable difference at these periods, so your system
clock is still alone. And the dot's own per-tick duties are free — `geometry()` 0.03 ms,
the tint 0.01 ms, click-through sync 0.15 ms — which is why the fix had to be the HUD.

**Verified.** 69 stub-level checks (tick period clamped and NaN-safe, the ring statistics,
`_move_rate` semantics including the 0.1 s span floor, `_lead` with no stamp / zero cap /
fresh age / stale age / a cap that binds, the geometry dedup firing and being invalidated,
the HUD step rounding not slowing the rings 20%, the plain paint drawing the grid and the
extra bars away while the hand is watched and putting them back at rest) and a 33-check
real-Tk pass on an off-screen panel with a fake detector: the two new rows build with 16 and
12, APPLY writes them through, no Greek leaks into the English panel, **37 canvas items
while tracking against 214 at rest**, and the measured cadence is 8.6 ms at an 8 ms refresh
with a calm HUD, 9.0 ms with the HUD animating at 30 plain frames (0.4 ms of damage),
**16.5 ms with the shipped defaults = 61 window moves a second**. Both harnesses repointed
`APP_DIR` and `CONFIG_FILE` at a temp folder and re-read your real `config.json` afterwards
by md5 *and* mtime to prove it was not touched.

### 7.21 "It is lagging so much the UI doesn't even work" — the machine was full (`r34`)

*"It is lagging so much the ui doesnt even work anymore..."*, with SYSTEM STATUS reading
**CPU 96 % / RAM 91 %**. Fifth lag report. Every earlier one had been a real JARVIS bug —
a shared thread (r32), his own HUD repaint (r33) — so the reflex was to look inside him
again. This time the honest first step was to look *outside*: read the whole process table
while the box was in the state the screenshot showed.

**What the process table said.** The CPU was not JARVIS's. Roblox, the editor (~1.4 cores on
its own), Thonny, WhatsApp, Samsung DeX and ShareMouse were already saturating the machine,
and of 7.7 GB addressable only ~1.6 GB was free. JARVIS with hand tracking on and nobody in
front of the camera was spending **~0.4–0.8 core-seconds a second** — real, but not the 96 %.
So the honest verdict for that exact moment is *"JARVIS is not your bottleneck right now,
everything on it is"* — and `Why is the dot slow?` now says so in those words instead of
blaming his own pipeline. But measurement also turned up **two things JARVIS spends no
matter how full the machine is**, and those are his to fix:

1. **MediaPipe ran at camera rate with no hand in view.** The detector thread looked at every
   frame (~27 ms a look) even when the room was empty and there was nothing to find. That is
   a quarter to a third of a core burned to confirm, 30 times a second, that nobody is there.
2. **The dot ticked at 60 Hz regardless of machine pressure.** A 16 ms tick is right on a
   calm box (r33) and pure contention on a saturated one, where Tk cannot honour it anyway
   and the extra reschedules just add to the queue everyone is fighting over.

**Cure 1 — idle-poll the model.** After `hand_idle_poll_s` seconds (default 5) with no hand
published, `_detect_loop` stops looking at every frame and looks **4 times a second**
(`HAND_IDLE_LOOK_S = 0.25`). The instant a hand appears it goes back to full rate, so the
worst case is a quarter of a second of extra wake-up latency once, after a long idle — not
something you feel. `hand_idle_poll_s = 0` turns it off. Measured A/B on the real camera and
real MediaPipe with synthetic empty-room frames:

| machine frozen at CPU 96 % / RAM 91 %, no hand in view | CPU (core-s/s) | model looks/s |
|---|---|---|
| r33: detector at camera rate always | **1.21** | 26.6 |
| **r34: idle-poll at 4 looks/s — what ships** | **0.43** | 3.8 |

That is **64 % less CPU** for the identical job of "notice when a hand shows up" (an earlier
run measured 0.81 → 0.33 = 60 %, both cures together 0.30 = 63 %). The status line is honest
about the state instead of hiding it: `the model idle-polls at 4 looks a second because no
hand is in view — it wakes within a quarter of a second of one appearing`.

**Cure 2 — yield when the machine is measured saturated.** `_machine_pressure()` reads
JARVIS's own monitor; `_late_ticks()` reads the dot's *own* tick clock. When either says the
box is full (CPU ≥ 88 % or RAM ≥ 92 %, or a tick median more than twice its scheduled
period), `_update_yield` steps down after **three** seconds of sustained pressure, and steps
back after **six** calm seconds so an oscillating machine does not strobe the pointer. Level
1 halves the dot's tick and the panel's calm frame rate; level 2 quarters **the panel only**.
`hand_yield_busy = false` turns the whole thing off. One busy second never costs you the
pointer — that is what the three-second dwell is for.

**Two bugs the measurement caught in my own first r34 design, before it shipped:**

- **Milliseconds compared against seconds.** The first `_late_ticks()` divided the period by
  1000, so the test read *"18 ms > 0.032"* and called **every tick on earth late**. On the
  CPU-96 % box that walked the yield straight to its deepest step and the dot dropped to
  **13.7 moves a second** — the exact crawl r31 was shipped to kill. Fixed to compare ms
  against ms, and against the *scheduled* period (32 ms at level 1), not the 16 ms knob, or
  the yield escalates behind its own cure.
- **Level 2 cost the pointer more than it saved.** Measured with a hand in view: tick 16 ms →
  **55.6 dot moves/s at 0.41 core-s/s**; the fourfold-slower tick 64 ms → **13.7 moves/s at
  0.33**. Slowing the dot that far bought back 8 % of one core and returned the pointer to a
  crawl. Since r33 had already *proved* the panel's paint is what starves the thread, the fix
  is to cap the dot at **one** halving and take the rest out of the panel (HUD paints
  9.4/s → 4.6/s). The decoration slows; your pointer does not.

`Why is the dot slow?` and the camera-health verdict both quote the yield state in plain
English — `I have yielded: the dot runs at 32 ms and my panel at half its frames so your
windows keep working` — and when the knob is on but he has not slowed yet, `I have not slowed
myself down yet — three seconds of this and I yield by myself, so one busy moment never costs
you the pointer`. No silent False.

> **Note (r37):** level 1 and level 2 here only ever reached the *dot* and the *panel*. The
> detector itself — the real cost while a hand is in view — stayed at camera rate, which is why
> a tracked hand still redlined the fan. `2026-10-17.r37` extends the yield to the model's look
> rate and adds a standalone ceiling; see §7.24.

**Verified headless** — nothing was ever put on screen (no window, no webcam, no dot). 70
stub-level checks (pressure from CPU alone / RAM alone / junk / no monitor; `_eff_tick_ms`
clamps and the dot's one-halving cap; `_late_ticks` with an 18 ms median not late but a
33 ms median late at level 0 and *not* late at level 1; the three-second down-dwell and the
six-second climb back with the "calm again" line; the knob-off path never yielding; a
200 ms median plus busy reaching level 2 with the dot still at 32 ms; every `_idle_poll_s`
clamp; `_idle_look_due` refusing an idle look then allowing it after 0.25 s and resuming
instantly on a real hand; the reordered `_fps_note` / `_yield_note` / `camera_verdict`
wording) and a **35-check invisible real-Tk pass** — `tk.Tk`/`tk.Toplevel` replaced with
subclasses that withdraw before they can map, hand tracking never started: both new Settings
rows build with defaults 5 and on, APPLY writes exactly `hand_idle_poll_s` and
`hand_yield_busy` (and `0` really reaches the temp `config.json`), RESTORE DEFAULTS puts both
back, no Greek leaks into the English panel, `_hud_paint_due` steps 3/5/10 for levels 0/1/2
at a 12 fps calm panel with a 3 fps floor, and the dot's own reschedule records 16/32/32 ms.
Both harnesses repointed `APP_DIR` and `CONFIG_FILE` at a temp folder and re-read your real
`config.json` afterwards by md5 *and* mtime to prove it was not touched.

### 7.22 "It switches to that 1$ budget version" — the cheap HUD is gone, and so is the flap (`r35`)

Three things the user reported at once, and all three were real:

**1. "The actual UI loads then turns into that budget version."** That was r33's `_hud_calm`:
the moment a hand appeared, `_draw_hud` dropped the grid, the corner brackets, two of the three
rings, the dashed arcs, 36 of the 48 tick marks, the glow layers and the ghost equalizer row and
redrew a 37-item plain panel. It was the right fix for the pointer starvation and the wrong
thing to show a person who wanted his panel — it read as the UI "failing over". **r35 deletes it
outright**: there is now exactly one `_draw_hud`, always full quality, and no flag anywhere picks
a cheaper look. The starvation it cured is handled by the two mechanisms that never change *what*
the panel is — `hud_calm_fps` (a lower repaint *rate*: same pixels, fewer of them; set it to 2-6
and the decoration nearly stops while the dot stays fluid) and the r34 yield (half, then a quarter
again when the machine is measured full). The old §7.20 and the §8 row were rewritten to say this
instead of praising the plain canvas.

**2. "It keeps kicking me out and moves back and forth, especially when something is written on
the log."** Two separate causes, both found by reading the code (nothing was put on screen to
measure it):

- The **r34 yield** made `_hud_paint_step` a *variable* number, but the visibility guard and the
  taskbar re-assert were still driven off the frame counter as `self.t % 15 == 7` and
  `self.t % 90 == …`. With a step of 3, 5 or 10 those modulo hits landed at wildly irregular
  times — sometimes several loop passes apart, sometimes not for a long while — so the "are you
  still up?" guard and the "can you still find my taskbar button?" fix ran on a stuttering clock.
  Both moved onto **monotonic-time gates** (guard every 0.5 s, taskbar every 3.0 s) in
  `_animation_loop`, exactly as the other slow duties already were.
- The **click-through HUD** marks the panel `WS_EX_LAYERED | WS_EX_TRANSPARENT` while a hand is
  tracked, and `sync_pass_through` runs about 12× a second. When the pointer passed over one of
  JARVIS's own controls — the typing bar, the toolbar, **or the solid log column on the right** —
  it flipped the panel *solid* to take the click, and turning solid also tore off
  `WS_EX_LAYERED`. Dropping and re-adding that style **re-composites the whole window**, which is
  the visible "flash / kick / jump" — and it happened *because* the pointer was over the log,
  precisely the user's observation. r35 keeps `WS_EX_LAYERED` steady while the feature is armed
  and only moves the `WS_EX_TRANSPARENT` bit (`_set_panel_click_through(..., keep_layered=True)`),
  so a momentary "solid" leaves the panel composited and invisible to the eye. The layer style is
  only fully removed when click-through is genuinely disarmed.

**3. "Add an option to hide the log."** There is now a `hud_show_log` setting (default on), a
**LOG** button at the right end of the bottom bar (`LOG: ON` / `LOG: OFF`), a **"Show the
communication log"** checkbox in Settings, and the voice commands **"hide the log"** / **"show
the log"** (Greek *"απόκρυψε το αρχείο"* / *"δείξε το αρχείο"*). Hiding it `grid_remove()`s the
right-hand frame — the canvas column keeps the grid weight and the empty log column collapses to
zero width, so the panel takes the whole window. Nothing is lost: replies you would have read in
the scroll-back still show on the panel as JARVIS's latest transmission line.

Verified without ever showing the user anything: **74 checks** in the logic harness (both r34 keys
plus `hud_show_log` default on, BUILD is `r35`, and `_hud_calm` proven gone from the source) and a
**46-check invisible real-Tk pass** (`tk.Tk`/`tk.Toplevel` withdrawn before they can map): the new
checkbox builds ticked, `set_log_visible(persist=False)` really `grid_remove()`s the column and
`grid()`s it back, APPLY writes `hud_show_log` through to the temp `config.json` and the live apply
hides the column, RESTORE DEFAULTS re-ticks it, and `"hide the log"`/`"show the log"` resolve to the
`hide_log`/`show_log` actions. Both harnesses repointed `APP_DIR`/`CONFIG_FILE` to a temp folder and
re-read the real `config.json` by md5 and mtime afterwards to prove it was untouched.

### 7.23 "Better, but the wobble is still very noticeable" — two re-frames were still firing (`r36`)

The recording the user sent still showed the panel flicker and take focus. r35 had *reduced* the
flap, not ended it, because `SetWindowPos(..., SWP_FRAMECHANGED)` — the one call that repoints the
whole window and repaints it — was still firing from two places. Both were found by reading the
code; nothing was put on screen to measure it.

- **The taskbar re-assert ran as a 3-second heartbeat.** `reveal_taskbar()` is polled from the
  animation loop, and `_set_taskbar_button` called `SetWindowPos(FRAMECHANGED)` on *every* poll to
  make the shell re-read the styles — even when the styles had not moved — and it did so **without
  `SWP_NOACTIVATE`**, so a re-frame that landed while you were typing in another app stole focus.
  That is the literal "kicked me out every few seconds". **r36 makes it idempotent**: `write()` now
  returns early when the wanted exstyle equals the current one, `SetWindowPos` runs only when the
  style really changed (Tk re-mapped and cleared it) *or* while the button is still unconfirmed
  (`reveal_taskbar` passes `force=True` only until the status reads `ok`), and it always passes
  `SWP_NOACTIVATE`. The one genuine re-frame no longer grabs the keyboard.
- **The click-through flip re-composited on every pass.** r35's `keep_layered` kept `WS_EX_LAYERED`
  set so the *pixels* stayed composited, but `_set_panel_click_through` still issued
  `SetWindowPos(FRAMECHANGED)` on every solid↔transparent transition — which happens ~12× a second
  as the pointer crosses JARVIS's own controls. Changing only `WS_EX_TRANSPARENT` is a hit-test
  change Windows applies the instant `SetWindowLongW` returns; it needs no frame re-read. **r36
  gates the call on `layer_changed`**: the re-frame and the `SetLayeredWindowAttributes`/`RedrawWindow`
  now run only when the *layered* bit is actually added or dropped, so a flip is invisible.

Verified without showing the user anything: a **12-check invisible pass** (a withdrawn, never-mapped
`tk.Tk`, no `JarvisApp`, no hand, no camera) wraps the real `SetWindowPos`/`RedrawWindow` and counts
calls. It proves the whole claim as call-counts: a correct taskbar style → **zero** `SetWindowPos`,
a forced poll → exactly one; `reveal_taskbar` stops forcing once its status reads `ok`; and a
transparent-only flip (window stays layered) → **zero** `SetWindowPos` *and* zero `RedrawWindow`,
while a genuine disarm that drops the layer → both fire, so the leftover composited pixels still
clear. `APP_DIR`/`CONFIG_FILE` were repointed to a temp folder and the scaffold deleted afterwards.

### 7.24 "My laptop is turning into a jet engine" — the hand model had no speed limit (`r37`)

Lag plus a redlined fan, and the cause was not a bug — it was the honest price of a feature nobody
had ever put a ceiling on. Hand tracking runs a webcam **and** MediaPipe, and `_detect_loop` called
`detect_for_video` on *every* camera frame while it followed a hand. r34 had already measured that
cost and written it down — "**a whole core**" — but both of its governors deliberately skipped it:
the **idle poll** only slows the model once the hand has *left* the view, and the **yield** only
slows the dot and the panel. So the moment you actually used the pointer, nothing was reining the
CPU back in. r37 gives the detector its own throttle, in `_look_due`:

- **`hand_detect_fps` (default 20, knob "Model looks a second")** caps how many times a second
  MediaPipe runs while a hand is up. The dot smooths by time and predicts ahead (§7.20), so 20 looks
  a second — or far fewer on a hot laptop — still feels live. `0` means look at every frame (the old
  behaviour, kept as the escape hatch for a fast machine that wants maximum fluidity); the value is
  clamped to a 5/s floor so it can never starve the pointer. *(The shipped default is now **12**, not
  20, and "0 = every frame" now also makes the camera ask for its own 30 — `MK 45`, §7.36.)*
- **The r34 yield now reaches the detector.** `_eff_detect_fps()` keeps two thirds of the asked rate
  at level 1 and a third at level 2, so when the machine is measured saturated the thing *eating* it
  is the thing that steps down — which is what §7.21 promised but never actually did to MediaPipe.
- **It is never silent.** The health line's `dot_latency_text()` now ends with
  `looking N times a second, cap M/s`, and when it is sitting on the cap it says why: `I am holding
  it down because the machine is busy`, or `raise 'Model looks a second' if the pointer should be
  livelier, or lower it to quiet the fan`. The `_yield_note` line gained `and my hand model to N
  looks a second`.
- **Ctrl+Shift+H** stops hand tracking outright in one keystroke — it closes the camera and the
  model and gives that whole core back — for when the fan is the problem *now* and you do not want to
  hunt through SETTINGS. Voice parity already existed ("stop hand tracking" / "turn on hand
  tracking"); the panel's own **Yield** box and **Model looks a second** slider are the gentler
  middle.

Verified headless (nothing on screen — no window, no camera, no dot): a **16-check** pass drove the
*real* `_look_due` / `_eff_detect_fps` / `_detect_ceiling_fps` methods on a real `HandControl` built
with a dummy app (no thread started) under a frozen clock, counting how many looks the gate permits
in a second of 100 arriving frames: cap 20 → 20 looks; cap 0 → every frame; idle → the r34 4/s
heartbeat; yield level 1 → under the cap, level 2 → under level 1; cap 3 clamps up to the 5/s floor;
a look stamp blocks the next millisecond; and `_idle_look_due` is confirmed gone (replaced by
`_look_due`). `APP_DIR`/`CONFIG_FILE` were repointed to a temp folder. BUILD is `2026-10-17.r37`.

### 7.25 "Only I should be able to minimise him" + "improve the frame rate" (`r38`)

Two reports on the machine after `r37`.

**1. The panel minimises on its own and I can't get back in.** The honest root cause was
`r29`'s own safety valve. The visibility guard undoes an accidental minimise (a taskbar-button
click on a borderless window *is* a minimise, with no title bar left to click back), but it used to
count rapid recoveries and, after **six in a row**, decided the fight was hopeless: it called
`apply_settings({"hud_stay_visible": False})` — which **wrote that to `config.json`** — logged
"I turned the guard off", and stopped. From then on every spontaneous minimise stayed hidden, and
the only way back was the corner chip (which a covering window can hide) or his voice. That is the
exact dead end. Since `2026-10-18.r38` **the guard never disables itself.** A single accidental
minimise is still undone instantly; a program that keeps taking the screen backs the retry off to
**about once a second** instead of giving up, keeps the click-me chip alive on every pass, says
once *what* is fighting it, and keeps bringing the panel back. The only thing that is now allowed to
keep him hidden is the **deliberate** dash-button hide (`_hidden_asked`), which is the "minimise
manually" the user asked for. `hide_guard_status()` reads `something keeps minimising me, so I bring
myself back about once a second and will not give up - only your dash button can keep me hidden`
during a fight, so the behaviour is never silent. (The tick box **"Bring myself back if something
hides me"** still means what it says: turn it *off* and a minimise does stay a minimise.)
*Two corrections after `r38`, so read this paragraph as the story it is:* `MK 44` made the dash
shrink the **window** into a corner of the screen and the user rejected it outright; `MK 45`
(§7.36) made a minimise a **paint state inside his panel** — the window never changes size or
place, so there is nothing for this guard to fight and `hide_guard_status()` deliberately says
nothing about a minimise any more. The only path that still parks the panel out of sight is
`test_visibility_guard`, which has to make it genuinely vanish to prove the guard works.*

**2. Improve the frame rate — there are no heavy graphics.** The lag was never the pixels, it was
**Tk item churn on the one thread the hand dot shares** (§7.20). Every HUD repaint called
`canvas.delete("all")` and rebuilt everything, including the ~66–74 background grid lines and 8
corner brackets that *never move*. `r38` splits the canvas into a **static** layer (grid + brackets,
tag `grid`, drawn once per window size and lowered behind everything) and a **dynamic** layer (every
moving item, tag `dyn`, rebuilt each frame through a tiny `_HudDyn` proxy that stamps the tag).
A repaint now deletes and recreates **only** the `dyn` items, so a full-screen panel drops roughly
70 static canvas items out of every frame — cheaper paint, more of the Tk thread for the pointer.
`r38` also raised the calm panel rate from `12` to **`15`** (`hud_calm_fps`) on the strength of that
cheaper paint. **`r39` puts the rate back to `12` and keeps only the cheap-paint win** — see §7.26.
`hud_calm_fps` stays a knob (2–30) if you want it livelier or cooler.

Verified headless (**26 checks, 0 failures**, nothing on screen): the *real*
`_stay_visible_guard` bound to a fake self proved a single hide is undone at once, a persistent
fight **never** writes `hud_stay_visible=False`, backs off to a calm ~1 Hz retry, keeps the chip,
explains once, always respects a manual (`_hidden_asked`) hide, and resets its counters when the
panel is visible again; the *real* `_draw_hud` on a recording fake canvas proved the grid is built
once per size and **not** rebuilt on a same-size repaint, that every item is tagged `grid` or `dyn`
(nothing is left un-tagged to pile up), that no `delete("all")` survives in the paint path, and that
resizing does rebuild the static layer; and the `_HudDyn` proxy was checked to tag `create_*` calls
while forwarding everything else untouched. `APP_DIR`/`CONFIG_FILE` were repointed to a temp folder
and no real window or canvas was built. BUILD is `2026-10-18.r38`.

### 7.26 "The framerate is even worse and jarvis is kicking me out" (`r39`)

`r38` backfired on the busy 8 GB machine. Two self-inflicted regressions, both undone in `r39`.

**1. Worse frame rate.** `r38`'s cached paint was a genuine win, but the *rate* bump `12 → 15` was
not: 25% more full repaints per second cost more than the cheaper paint saved on a saturated box.
`r39` sets `hud_calm_fps` back to **`12`** and keeps only the static-grid/`dyn` cache. Net effect vs
`r37`: strictly less work per frame at the same 12 Hz — never more repaints than the user had before.

**2. "Kicking me out."** The `r38` guard brought the panel back relentlessly (about once a second
during a fight), and every bring-back went through `raise_above()`, which **activates** the fullscreen
window — stealing the keyboard from whatever the user was typing in. So the very thing that stopped
him being stuck also kept yanking focus. `r39` adds a **quiet** recovery used *only* by the automatic
guard: `raise_above(quiet=True)` records `GetForegroundWindow()` before raising and, once the panel is
visible again, hands the keyboard straight back to that app (never to JARVIS's own window, which would
just restart the fight). The user sees his panel come back but keeps his typing — the same
`SWP_NOACTIVATE` principle that ended the `r36` taskbar flash, now applied to the guard. A panel the
user asked for (chip click, *"come back"*, gesture) still raises normally and takes focus, because
there he *wants* it. `IS_WINDOWS`/`_win_style_funcs` gained proper 64-bit signatures for
`GetForegroundWindow`/`SetForegroundWindow` so a real handle never comes back truncated.

Verified headless (**8 checks, 0 failures**, no window, no camera, temp `APP_DIR`): the *real*
`raise_above` bound to a fake self and a fake `user32` proved a quiet raise restores focus to a foreign
window, a non-quiet raise leaves focus alone, and a quiet raise does **not** re-focus our own window;
the *real* `_bring_back` forwards `quiet` to `raise_above`; the *real* `_stay_visible_guard` recovers
with `quiet=True`. `DEFAULT_CONFIG["hud_calm_fps"]` is asserted to be `12`. BUILD is `2026-10-19.r39`.

### 7.27 "The frame rate is still bad — add more frames" + the hologram experiment (`r40`)

Two separate asks in `r40`: a real frame-rate fix, and an **experimental** feature the user asked to
build overnight and keep **off** in the normal copy.

**1. More animation frames, for less CPU — the paint is split in two clocks.** For every build since
`r33` the cost of a repaint was dominated by **`create_text`**: Tk measures and lays out a font on every
single text item, and the HUD drew roughly 25 of them (the four stat bars, the clock, the state word,
the badges, the latest transmission) on the same frame as the cheap rings/arcs/ticks/equalizer. The
`r38` static-grid cache never touched that, and `r39` had to drop the rate back to `12` because more
*full* repaints cost more than the cheaper paint saved. `r40` stops paying for text on the motion clock
at all. The canvas now paints on **two independent clocks**:

- the **`"dyn"` geometric layer** (rings, arcs, 48 ticks, equalizer bars, core ovals, mic dot) — cheap,
  redrawn on every frame at `hud_calm_fps`, which goes back up to **`16`** because a motion frame no
  longer drags 25 text items with it;
- the **`"txt"` layer** (stats, clock, state label, badges, core name, latest transmission) — the
  expensive `create_text` items, redrawn only a few times a second at `hud_text_fps` (default `6`),
  **or the instant something they actually say changes** (`_hud_text_dirty`, set by a new state, a new
  reply, or a window resize — so his answer never looks a beat behind).

`_draw_hud` now `delete`s and rebuilds `dyn` and `txt` separately (the static `grid` still builds once
per size); there is no `delete("all")` left. A grid item and a text item can no longer be rebuilt in the
same pass, which is exactly what the headless test asserts. The panel gains frames by making each frame
cheaper, not by raising one global rate and hoping. Both rates are knobs: **SETTINGS → Hand tracking →
"my panel's frames per second while tracking"** (`hud_calm_fps`, 2–30) and **"Text repaint (fps)"**
(`hud_text_fps`, 1–15). The hand status line now ends with a measured readout —
`panel: 12 motion + 6 text repaints a second` — so "is it smoother now?" is a number, not a feeling.
(`r40` shipped this at `16` motion; `r41` returned it to `12` — see §7.28.)

**2. The hologram.** When you ask a specs question — *"how are my specs running?"*,
*"how's my CPU"*, *"what's my battery"* — and the hologram is switched **on**, JARVIS still answers in
text and voice, **and** puts up a glowing hologram over the machine: a wireframe laptop and its parts
(CPU die, RAM, cooling fan, battery, drive, network), each with a live number under it. A general specs
question tours *around* the machine (laptop → CPU → RAM → fan → battery → drive → network) like walking
around a 3D model. The pictures are **pre-rendered PNGs** in a `hologram\` folder, swapped on screen on a
slow timer with a sweeping scan line and a bob — no 3D math, no per-frame rendering, so a machine that
already struggles with the hand HUD is not asked to draw a scene. It is a borderless, topmost window whose
black background is keyed out (`-transparentcolor`) so the hologram looks like it floats; a single pinch
or click, or *"hide hologram"*, dismisses it, and it auto-hides after `hologram_seconds` (default 6).

It is **OFF by default** (`hologram_enabled: false`), so the normal `jarvis.py` and `JARVISBUND` are
unaffected unless you turn it on. Two ways to switch it: **SETTINGS → Hologram → "Show a hologram when I
ask about my specs"** (with a **"Preview the hologram"** self-test button and a status line that says how
many pictures loaded, or warns that the `hologram\` folder is empty), or by voice — *"hologram on"* /
*«άναψε το ολόγραμμα»*, *"hologram off"*, *"show hologram"*, *"preview hologram"*, *"hide hologram"*.
If the feature is on but the pictures are missing, `hologram.show()` simply declines and the plain text
answer stands — a missing art folder can never blank out a real reply. A second experimental bundle,
**`JARVIS-EXP`**, shipped the same single-file JARVIS with `hologram_enabled` **on** and the PNGs already
inside; it was built by `make_exp_bundle.py` and **retired at `MK 85`** — the folder and the builder are
gone, and the switch now lives in `jarvis.py` / `JARVISBUND` alone, so there is one thing to install
instead of two. The wireframe art itself is
generated by `_r40_gen_holo_assets.py`, a pure-stdlib PNG writer (no Pillow, no image service).
*That generator is history: `MK 43` replaced it with `_mk43_gen_holo3d.py`, which draws every concept as a
3-D object at 16 angles — see §7.34.*

Verified headless: the two-clock paint split (23 checks — `dyn` rebuilds without touching `txt`, `txt`
only on its clock or when dirty, resize rebuilds the grid and marks text dirty, no `delete("all")`,
measured fps readout) and the hologram decision paths (17 checks — `hologram_enabled` defaults off,
`has_art`/`_files_for` skip missing files, `_holo` returns an action **only** when enabled *and* the
concept has art, `status_text` tells the truth about an empty folder, and `show()` returns before it ever
builds a window when disabled or art-less). No window, no camera, `APP_DIR` repointed to temp; live
`config.json` untouched. BUILD is `2026-10-19.r40`.

### 7.28 "It is randomly kicking me out of the interface — started when you added the bar up top" (`r41`)

The user's screenshot showed the **hand bar** (`BE QUIET · MIC OFF · HELP · SETTINGS · HIDE BAR`) across the
top with hand tracking on. That bar and the floating pointer dot are **separate topmost windows**, and they
were the thing stealing the keyboard — not the hologram (which was off and never appeared), and not the panel
guard (already made quiet in `r39`).

**Why it looked random.** With `hand_dot_persist` off, the dot window is **hidden when the camera loses the
hand and re-mapped the instant a hand appears**. Tk *activates* a top-level window when it maps it, and an
activated window takes the foreground — so every time he raised or lowered his hand, the dot popped back and
stole the keyboard from whatever he was typing. It is not random; it is the hide/show cycle, which is why it
only bit people with hand tracking on. The `r36` note in §7.24 is the same family of bug on the panel itself.

**The fix.** A new `_make_no_activate(hwnd)` helper sets **`WS_EX_NOACTIVATE`** on the dot overlay and the hand
bar (and their Tk frame parent). That style makes a window that can still paint over everything and still be
pinch-clicked, but can **never become the focused window** — exactly what a decorative pointer and a button
strip are. It is applied once at creation, so every later re-map is covered. `HandControl.status_text()` now
says `dot cannot block the keyboard: …` / `bar cannot block the keyboard: …` **only if Windows refused the
style**, so a healthy build stays quiet but a refusal is never silent.

**And the frame rate.** `r40` had raised `hud_calm_fps` to `16` on the theory that the text split made extra
frames free. On the user's saturated box it did not — `r41` returns it to the validated **`12`**, and the text
split is kept because that is the genuine win: a `12` fps motion tick with text on its own `6` fps clock is
strictly cheaper than `r39`'s `12` fps full repaint, so the animation is smoother *at* the old rate, not above it.

Verified headless: `_make_no_activate` is applied to a real off-screen frameless topmost window and the
`WS_EX_NOACTIVATE` bit is read back set with `GetWindowLongW` (6 checks — off before, on after, idempotent,
empty-handle guarded); `DEFAULT_CONFIG["hud_calm_fps"]` is asserted `12`. No window on the user's screen,
`APP_DIR` repointed to temp, live `config.json` untouched. BUILD is `2026-10-19.r41`.

### 7.29 "Do the rename. Asking about my specs does nothing, preview says no pictures, widen Settings, and the hologram must not be only for specs" (`MK 41`)

**The version scheme is the user's now.** Builds stop being `2026-10-19.rNN` and become **`MK <n>`**: the
generation is `MK 41` (it was `MK 40` with the two-clock HUD + first hologram; the pinch focus-steal fix was
`MK 40-1`), a bug fix inside a generation is a sub-number `MK 41-1, MK 41-2 …`, and only a genuinely new
capability rolls the base up. `BUILD = "MK 41"` and a new `BOOT_BASE_MK = re.sub(r"\s*-\s*\d+\s*$", "", BUILD)`
strips any patch suffix, so **the last line of the boot log before he speaks is always `<base> fully
operational. Starting systems...`** (here `MK 41 fully operational. Starting systems...`), emitted at the end of
`_announce_boot` just before the `say` greeting. The historical `rNN` rows above stay as the accurate timeline;
new work is stamped `MK`.

**Why "asking about my specs does nothing" had two causes.** (1) *"how are my specs running"* is deliberately in
`_SENSOR_NEVER_RX` (a *specs* question usually means a shopping/knowledge question, so `sensor_question` refuses
to treat it as this machine's readout) and there was **no branch that answered it as a status** — it fell to the
AI brain with no hologram. (2) The user runs the **`JARVISBUND`** copy, and `make_bundle.py` never copied the
`hologram\` folder, so `_holo()` saw `enabled() == True` but `has_art() == False` and returned `None` — text only,
and **Preview** printed *"there are no pictures to show."* Both are fixed: a new branch
`if … or hologram_concept(text) == "system": return (describe_system(), self._holo("system"))` answers a specs /
*system status* / *diagnostics* / *how's my machine* question and tours the model; `hologram_dir()` now checks
**both `APP_DIR\hologram` and `<cwd>\hologram`** (first one that holds a PNG wins); and `make_bundle.py` copies
the `hologram\` folder into `JARVISBUND` so the main copy ships its art too.

**The hologram is no longer only for specs (`_HOLO_TRIGGERS` / `hologram_concept`).** A broad, ordered
phrase→concept table maps as many intents as we have art for, first match wins, and `_holo` still drops the
action when the feature is off or a concept has no picture — so this can never blank a reply. Wired into the
command path: **system** (specs / *how's my machine* / diagnostics), **cpu**, **gpu** (a new readout branch on
`graphics`/`gpu` + a stat word), **ram**, **storage** (a new free-space readout via `shutil.disk_usage`),
**network**, **battery**, **temp**/**cooling**, **clock** (the time and date branches), **weather** (the weather
branch), and **music** (the volume / mute branch). `HOLOGRAM_CONCEPTS` gained `gpu/clock/weather/music` with new
art. The art is pure-stdlib again (`_r40_gen_holo_assets.py`, `ImageGen` was 403): **14 PNGs** written to the
dev folder and `JARVISBUND\hologram` in one run (a third copy went to `JARVIS-EXP\hologram` until that
folder was retired at `MK 85`).

**Wider Settings:** the scrolling canvas width went from `min(560, screen-120)` to `min(820, screen-60)`, so a
label like *"Show a hologram when I ask about my specs"* fits on one line instead of wrapping unreadably.

**A little more frame rate, the safe way:** rather than raise the repaint *rate* again (which bit `r38`/`r40`), a
motion frame now builds ~30% fewer canvas items — `n_ticks` 48→36 and the equalizer capped 32→22 bars (each bar
is two rectangles) — and that saved paint is returned to the hand dot that shares the Tk thread (the §7.20 / §7.33
finding). `hud_calm_fps` stays `12`.

Verified headless (no window on the user's screen, `APP_DIR`/`CONFIG_FILE` pointed at temp): from **inside
`JARVISBUND` with a foreign cwd**, `hologram_dir()` resolves to the bundle folder, `has_art()` is `True` for all
11 concepts, the system tour finds 10 files, `BUILD` is `MK 41` with `BOOT_BASE_MK` `MK 41`, and
`hologram_concept("how are my specs running") == "system"`. `jarvis.py` md5 is byte-identical across
`jarvis.py` and `JARVISBUND/jarvis.py` (a third copy in `JARVIS-EXP` matched until that folder was retired
at `MK 85`); the live `config.json` md5 is unchanged.

**Where this scheme went afterwards.** He took the numbering back in `MK 42-8`, and the section headings below
that carry `MK 43` … `MK 49` are his `MK 42-1` … `MK 42-7 — those sections stay as the accurate timeline, and
§7.42 has the mapping table. `MK 43` as it means *today* is the azure panel and the loading screen (§7.43),
its first patch `MK 43-1` is the reactor rebuilt as the video's ball of light (§7.44), and its second patch
`MK 43-2` is that ball of light measured off the recording instead of remembered (§7.45) — the boot line
still names only `MK 43`, so read the `(build …)` stamp on the first SYSTEM line to tell them apart.

### 7.30 "Why does 'show me the hologram' bring the log back instead?" (`MK 41-1`)

A one-word bug. The log-visibility check tested `"log" in text` — and **"hologram" contains the
letters "log"** (ho-**log**-ram), so any hologram sentence that also said "show"/"hide" was caught by
the log branch *before* the hologram branch could run. Saying *"show me my specs on a hologram"* or
*"show me the hologram"* answered *"Bringing the communication log back."* Fixed by matching the whole
word only (`re.search(r"\blog\b", text)`), so "log" still works and "hologram" no longer triggers it.
The bare *"show me the hologram"* / *"preview the hologram"* phrasings now also reach the preview
branch (widened from an exact-string match to any *hologram + show/preview/display/bring up/test*
that is **not** about a specific part — a specs sentence still falls through to the full readout so
you get the number *and* the picture). The Settings **Preview** button no longer overwrites the
diagnostic with a bare "no pictures to show"; it keeps the line that names the folder it searched.
This is a bug fix, so the version is **`MK 41-1`** — the boot line still reads *"MK 41 fully
operational"*, because `BOOT_BASE_MK` strips the `-1`. Verified headless: `"show me my specs on a
hologram"` → concept `system` (no log match), `"show me the hologram"` → preview (no log match),
`"show the log"` / `"hide the log"` still route to the log. `jarvis.py` md5 identical across the three
copies.

### 7.31 "Previewing the hologram does nothing" (`MK 41-2`)

The art was found and loaded, the window was created — but it drew itself into a corner and stayed
invisible. The first `_draw` centred the picture using `canvas.winfo_width()`, and on a freshly
mapped window that is **`1`** until Tk processes the map event. On a busy machine — the same
starvation behind "the frame rate tries to load but doesn't" — that event can be delayed past the
whole preview, so the centre computed to `0` and every item landed off-canvas. Fix: `_place` now
stores the size it configured (`self._cw/_ch`) and `_draw` centres on that instead of the unrealized
`winfo` value, and `show()` calls `update_idletasks()` right after `deiconify()` to force the window
to realize before the first paint (and re-asserts `-topmost`). Verified headless with a withdrawn
root and an intentionally-unrealized 1×1 canvas: the image now centres at `(200, 215)` from the
configured size and 12 items are drawn, where the old code would have drawn at `(0, …)`. Bug fix, so
the version is `MK 41-2`; the boot line still reads *"MK 41 fully operational"*.

### 7.32 "Still kicks me out sometimes, and the hologram still does nothing" (`MK 41-3`)

**The keyboard steal that remained was a due timer.** `attention()` — which a finished
timer/alarm/reminder calls on the Tk thread — did a *non-quiet* `bring_back()` **and**
`entry.focus_force()`, so every reminder activated the fullscreen panel and grabbed the
keyboard from whatever the user was typing elsewhere. That is the "sometimes" (it only
fires when something comes due). Now a due timer raises the panel **quietly** (it still
appears and flashes, the chime and spoken line still announce it) and **does not** take
focus; only an explicit "come back" voice command keeps the focus grab, because there the
user asked for it. (`raise_above(quiet=True)` already hands the keyboard back — r39 — so
the quiet path is the safe one.)

**The hologram now reports exactly what it did instead of failing silently.** `show()`
sets `Hologram.last_verdict` at every step — *"hologram is OFF … press APPLY first"*,
*"no PNGs in <folder>"*, *"the window could not be created"*, *"found N PNGs but Tk could
not decode any"*, or on success *"shown system: window mapped 480x520 at +720+120,
see-through on"*. The SETTINGS **Preview** button prints that verdict, so a blank preview
names its own cause (e.g. `NOT mapped`, or `see-through unsupported`) rather than the user
guessing. The hologram window also gets `WS_EX_NOACTIVATE` like the dot and the hand bar,
so showing it can never steal the keyboard either. Bug fixes, so `MK 41-3`; boot line
unchanged. Verified headless: the two pre-window verdicts (OFF / no-PNGs) return without
creating any window; `py_compile` clean on all three copies.

### 7.33 "Fix that. The camera is tanking the fps. Fix the fps and most importantly the holograms — and make them rotatable" (`MK 42`)

**The hologram had never once opened a window.** The user's own SETTINGS screenshot said
it: *`...d not be created`* — *"the hologram window could not be created"*. Since `r40`
the window builder bound the drag handlers with

    win.bind("<Button-1-Press>", ...)      # INVALID

and Tk calls that *"extra characters after detail in binding"* and **raises**. The
`except Exception` around it swallowed the error into the verdict string, so every
attempt to show a hologram died in the same place. That means the `MK 41`, `MK 41-2` and
`MK 41-2`/`-3` diagnoses (art discovery, off-canvas paint, z-order) were all **upstream
of a wall that blocked everything** — three rounds of fixes could not have made a
difference, and none of them had been tested against a window that ever existed. Fixed
with the patterns Tk actually accepts, on the canvas (which is the widget under the
cursor, not the bare toplevel):

    cv.bind("<ButtonPress-1>", self._drag_start)
    cv.bind("<B1-Motion>",     self._drag_move)
    cv.bind("<ButtonRelease-1>", self._drag_end)

and `_open_win()` now records the exception text itself (`self._open_err`, printed in the
verdict) so a future failure there names its own cause instead of lying about the art.
Proven **headless** before touching it: the invalid pattern is rejected by real Tk, the
valid trio is accepted, and no test ever maps a real window (§8 of the standing rules —
never put a window on the user's screen to measure).

**Rotatable.** Two halves, because "rotate" costs CPU you do not have:

1. *The art is baked at 16 angles.* `_r40_gen_holo_assets.py` now draws every concept
   16 times, `22.5°` apart, and writes `cpu.png`, `cpu_r01.png` … `cpu_r15.png`. The
   rotation lives in the generator, once, at ~`0.07 s` per frame — rotating pixels in
   pure Python every frame was never going to run on this box. **224 PNGs (2.8 MB) per
   hologram folder**; every piece of art fits inside a 250 px radius of centre so no
   angle clips. In-plane spin, not 3D yaw: the pictures are flat, and a flat drawing seen
   edge-on is invisible. The window's own brackets stay square — they are the window, not
   the thing that turns.
2. *Only one step is loaded.* `show()` holds the current concept's 16 frames in
   `self._frames` and nothing else; changing tour step drops the old list. Caching 16
   angles × 10 concepts would have been 160 images on an 8 GB machine.
   `_frame_index()` maps `self._angle` onto that list, `_tick()` advances the angle by
   `hologram_spin × dt` degrees, and `rotate(deg)` / a left-right drag over the picture
   set the same angle. `subsample()`/`zoom()` **return a new image** and only take
   integer factors — two bugs the test caught here (`img.subsample(...)` was discarded,
   and `int(round(640/453)) == 1` meant "no shrink at all"), now
   `img = img.subsample(max(2, ceil(native / target)))`.

New knobs and voice: `hologram_spin` (degrees a second, default `90`, `0` = still) gets a
**Spin speed** slider in SETTINGS, and *"rotate the hologram"*, *"turn the hologram to the
left"*, *"spin it faster"*, *"stop the hologram spinning"* route to `holo_rotate:±45` /
`holo_spin:*1.5|/1.5|0`. A plain click still puts the hologram away; a drag of less than
4 px counts as that click, so the two do not fight. `hologram_fps` (the overlay's **own**
clock, `12`) is deliberately **not** `hud_calm_fps`, which stays at the validated `12` —
see `r38`/`r39`/`r41`; three prior raises of that one regressed this machine and this
batch adds no more HUD repaints.

**The fps: the camera pays.** The user's evidence was a pre-camera build on a USB stick
with a perfect frame rate, and that boot measures a good rate and then loses it. Both are
true and both are the camera, so `MK 42` spends the camera's budget only when it is not
being used:

- **The camera starts after the greeting, not during it.** Hand tracking used to be
  armed in the middle of boot, so the panel measured its frame rate, said hello, and only
  then had it taken away. Now boot records `_hand_wanted_at_boot` and, once the greeting
  is done, `root.after(hand_start_delay_s * 1000, hand.set_enabled, True)` — default
  **4 s**, with the log saying *"I will open the camera for hand tracking in 4 s…"* so it
  is never mistaken for a failure. `0` restores the old eager start, and the delay is
  a **Camera opens (s) after boot** slider (0–15) in SETTINGS → Hand tracking; it is
  read when tracking is armed, so it takes effect on the next start.
- **SETTINGS and a hologram put the camera to sleep.** `HandControl.set_ui_pause(True)`
  stops `_grab_loop` reading and `_detect_loop` looking; both wait on the flag, so the
  expensive threads are parked rather than merely slowed while you are in a window that
  needs the mouse and the CPU. The pause is released on the SETTINGS window's `<Destroy>`
  (guarded by `if ev.widget is win`, so a child widget's destroy does not end it early)
  and by `hologram.hide()`. `JarvisApp._set_ui_pause()` refuses to wake the camera while
  the other one is still up, and a new **Sleep the camera while SETTINGS or a hologram is
  open** checkbox (with `hand_pause_ui`) turns the whole idea off if you disagree.
- **A pause must not look like a dead camera.** `r31` reports *"the camera froze"* when
  frames stop arriving; a deliberate pause stops them. So the grab thread's `resume` path
  resets `last_good` and `resync_until = t + 0.6` and skips that first post-pause frame,
  which means the backlog of frames the driver queued while asleep cannot trigger a false
  alarm.

**Window order, learned from the dot (`r31`) and now enforced by the test.** `_open_win()`
creates the `Toplevel` and **withdraws it immediately**, so Windows never gets a chance to
flash an empty overlay at its default size and position before `_place()` has said where it
belongs; `show()` then does `deiconify()` → `update_idletasks()` → re-assert `-topmost`/`lift`
→ `hologram._draw()`. The `WS_EX_NOACTIVATE` style is applied **after** that map, not in
`_open_win()`, because Tk rewrites a window's own styles when it maps it — a style set while
withdrawn is simply undone by the map, and a hologram that steals the keyboard on the way in
is the "kicking me out" complaint reborn. The verdict line now says which happened
(*`…, keyboard: ok 0x08000004`* / the refusal text), so it is never silent. The invisible
harness asserts that exact sequence (`deiconify` before `update_idletasks` before
`noactivate`) with a fake window that records its own call order — and that no test ever
mapped a real window.

`MK 42` is a new capability, so the base number rolls (see §7.29 for the `MK` scheme); the
boot line reads **"MK 42 fully operational. Starting systems..."**. Verified with an
invisible harness (withdrawn root, `FakeWin`/`FakeCanvas` that forward `bind()` to real Tk
widgets so the patterns are genuinely validated, scratch `APP_DIR`/`CONFIG_FILE` in a temp
folder, never the live `config.json`): window creation, the three bindings, all 16 angles
decoding, downscale to the target, the angle→frame mapping `[0,0,1,8,15]`, paint landing
inside the canvas while `winfo_width()` deliberately lies (`1`), `rotate(90)` turning it a
quarter, spin clamping and NaN, graceful degradation when only the unbaked PNG exists,
`set_ui_pause` on/off/knob-off, and all seven command routings. *Never show a real window
to test this* — a `Toplevel` flashes on screen the moment it is created, which is the
standing rule.

### 7.34 "This isn't a hologram, it's a small picture on top of JARVIS" — screen-sized art, the panel out of the way, a real machine that turns, live specs inside the transparent base (`MK 43`)

Four separate complaints in one sentence, and all four were real:

> *"Cmon this isnt a hologram this is a small picture on top of jarvis so you couldnt even
> see it. I said to minimise the jarvis window and also show an actual laptop that rotates.
> Then the part with the specs (down of the laptop) becomes transparent and jarvis shows you
> the cpu and stuff. Do this for ALL of the holograms you have made and make others too.
> Lastly make them screen-sized not like 5 cm."*

**1. It was about 5 cm because the code asked for it.** `MK 42` sized the overlay with
`max(180, min(int(min(sw, sh) * 0.42), 620))` and then reached that size by
`PhotoImage.subsample()` — Tk's only shrinking operation, which throws whole pixels away.
On a 1920×1080 screen the target was 620 px, so a 1094 px picture was halved to 547 px and
sat on top of JARVIS's own fullscreen panel, which is why "it's a small picture on top of
JARVIS" was literally true. `MK 43` replaces the target with a box that *is* the screen
(`_screen_box()`: `sw - 56` by `sh - 110`, no 620 px clamp anywhere) and one integer scale
rule (`_fit()`): **zoom 2** when the art is smaller than half the box, **native** in the
normal case, **subsample 2** below 0.55×, **subsample 3** below 0.28×. The common path is
now *no resampling at all*, and the position maths lets a too-tall picture run its ground
shadow off the bottom rather than halving the machine to be tidy (`y = sh * 0.5 - ch * 0.44`,
`x` unclamped so a wide picture overflows both edges evenly).
**`MK 44` re-measured both halves of that sentence**: the art is baked larger (1286×962,
§7.35), the shrink floor became **1.0** (a frame that already fits is never subsampled), and
the position maths gained a bottom clamp (`y = min(y, sh - ch)`, so the caption and the base
are never below the screen). The `_hide_panel()` it points at is a **minimise**, not a close —
`MK 44` read that as putting the window in a corner of the screen and it was replaced in
`MK 45`, where the panel stays exactly where it is and only the reactor shrinks into a corner
*of the panel* (§7.36).

**2. The art is now a machine, not an icon.** `_mk43_gen_holo3d.py` (pure stdlib: 3-D
perspective projection → unfiltered RGB8 PNG, no pip, no network) re-drew **all** 20
concepts as a real object on a glowing base — the laptop has a hinged lid, a keyboard deck
and a cutaway in the deck; `cpu`/`gpu`/`ram`/`storage`/`board` are chips on that same deck;
`temp` is a finned heatsink with a fan; `network` is a wireframe globe; `battery`, `clock`,
`weather`, `music`, `display`, `keyboard`, `ports`, `mic`, `camera`, `os`, `fan`,
`heatsink`, `power` and `globe` each get their own 3-D drawing. Every one of them is baked
at **16 yaws** (`cpu.png`, `cpu_r01.png` … `cpu_r15.png`), so *every* hologram turns, not
just the laptop: 320 PNGs plus one `anchor.json` per folder, and the old flat
`laptop_1…laptop_4` art is gone. `_r40_gen_holo_assets.py` is superseded and deleted.

**3. `anchor.json` is what lets the numbers live inside the picture.** The generator writes
`{"scale":403,"pitch":32,"lean":14,"yaws":16,"concepts":{"cpu":{"canvas":[1094,820],
"hole":[[0.5005,0.6328], …16 entries]}}}` — the canvas size and, per yaw, the **fractional
centre of that concept's cutaway**. `_draw_readout()` converts the fraction of the *frame
it is drawing* into canvas pixels, so the readout follows the machine as it turns instead of
drifting off the hole, and it paints at most 3 lines at a font size derived from the picture
height. Two details are load-bearing: the text's shadow colour is `#04101a`, **not** pure
black, because `-transparentcolor #000000` keys out exact black and a black shadow would
punch a hole through the letters; and the values come only from `monitor.stats` (already
cached by the sensor thread) and `hologram_facts()` (read once: cores, Windows build, screen
size, keyboard/mouse/USB/COM counts via `winreg`, mic count via `waveInGetNumDevs`) — a
syscall on the Tk thread mid-animation is a dropped frame, so the readout refreshes twice a
second from those caches and never asks the machine anything new. A concept whose numbers
cannot be read paints **no** lines rather than a zero.

**4. JARVIS gets out of the way, and stops taking the keyboard.** `show()` now calls
`_hide_panel()` before it maps: it marks `_hidden_asked = True` (so the visibility guard
stands down instead of fighting the overlay twice a second), opens the click-me chip, and
parks the fullscreen panel by geometry through the dash button's own proven `_park()` route
(`ShowWindow` is still never touched — on this machine it kills the process). `hide()`
undoes *exactly* that park: `_parked_by_holo` means a panel the user hid himself is left
hidden, and the bring-back is `bring_back("", quiet=True)` so neither opening nor closing
can grab the keyboard. The overlay window gets `WS_EX_NOACTIVATE` **both** before and after
the map, because on this box the map itself is an activation. `_hide_panel()` reports which
of those happened and the verdict prints it (`… panel: panel parked, keyboard: ok 0x…`).
The HUD also stops chasing its own cap while nothing can be seen: the new
`JarvisUI._hud_asleep()` skips the panel repaint entirely while the panel is parked, while a
hologram owns the screen, or while the root is iconic/withdrawn. `hud_calm_fps` is **still
12** — three previous raises (`r38` 15, `r40` 16, `r41` 16) each regressed this machine.

**5. Turning a screen-sized picture 16 ways would have frozen Tk, so decoding is lazy.**
Measured on this box with a withdrawn real-Tk benchmark: one PNG decode at that size is
**20–25 ms**, `subsample` 1.4 ms, `zoom` 16.5 ms, canvas repaint ~0 ms. `MK 42` decoded all
16 angles per step up front, which is a third of a second of a starved Tk thread before a
single pixel appears. `_ensure_frame(k)` now decodes **one angle when it is first looked at**
and caches it, with a 30 ms ceiling so a drag (`B1-Motion` fires ~100×/s) cannot queue a
flood of decodes; `_show_step()` clears the cache so memory holds one step's angles
(≤16 images), not 9 steps × 16. A hologram that is watched from the front decodes exactly
one picture; a full turn decodes sixteen.

**6. Six new questions answer themselves, with their own hologram.** `_HOLO_TRIGGERS` and
`HOLOGRAM_CONCEPTS` gained `display`, `keyboard`, `ports`, `os`, `mic`, `camera` and `board`,
and `CommandProcessor._hw_readout()` answers them from Windows without a driver or a probe
(*"how many usb ports do i have"* → `I can see 40 USB device(s) and 4 serial port(s)
attached.`). `_camera_answer()` says what the camera is doing without opening it — probing
the webcam to find out whether there is one is a visible measurement, and hand tracking
already knows. The branch only fires when no order verb is present (*"open the camera"* is
still an order, not a spec sheet), which the harness asserts. Two routing bugs surfaced
while wiring this and are fixed: `"how many keyboards do i have"` matched nothing because the
trigger words had no plurals, and `"what resolution is my screen"` was being answered as a
**screenshot request** because `"my screen"` is a `_SCREEN_TRIGGERS` word — `_screen_flow()`
now stands down on a facts question about the screen's own numbers (`_SCREEN_FACT`), so
*"look at my screen"* still captures while *"what resolution is my screen"* reports pixels.
Triggers are matched in order, gpu before display, so *"what is my display adapter"* stays a
graphics question.

**7. A hologram you cannot read in six seconds is not a hologram.** `hologram_seconds`
defaults to **14.0** (was 6.0) and `_seconds()` clamps to 3–40 s with a NaN guard, because
14 s at the default 90 deg/s spin is a revolution and a half. **`config.json` files written
by an older build pin `hologram_seconds: 6.0` and `hologram_fps: 8`** — those were *our* old
defaults, not a choice, and they have no SETTINGS knob, so they were migrated to 14.0 / 12
in all three copies. If a hologram still feels too brief, that key is where to look.

`MK 43` is a new capability, so the base number rolls (§7.29 for the scheme); the boot line
reads **"MK 43 fully operational. Starting systems..."**. Verified by an invisible harness
(`_mk43_test.py`, then deleted): 16 phrase routings plus the plural/verb regressions, art
presence in **all three** folders (320 PNGs + `anchor.json` each, no `laptop_1..4`
survivors), `_screen_box()` at 1024/1366/1920/3840 and `_fit()` on six screen/art
combinations, then a **real withdrawn Tk canvas** proving one angle decodes on show (65 ms),
one more on a dragged angle, the 30 ms flood guard, a step change dropping the old cache, 18
canvas items painted per angle and 6 of 7 readout texts landing inside the cutaway band, then
`show()`/`hide()` against a fake window: parked exactly once, `_hidden_asked` set, camera
paused and handed back, window sized 1146×902 from the picture, restore quiet
(`bring_back("", quiet=True)`), frames freed, and a panel the user parked himself left
parked. The user's live `config.json` was compared byte-for-byte before and after —
untouched. *Nothing was ever mapped*: the root is withdrawn at `+32000+32000`, the hologram
window in the test is a plain object, the camera is never opened and no hand frame is fed.

### 7.35 "Nevermind, make it a bit bigger… and when I say minimise JARVIS I mean *this* part of JARVIS — don't throw me out of the app" (`MK 44`)

Three asks in one message, and the middle one was a correction of `MK 43`:

> *"Hologram could be better but serves me for now. Actually nevermind make it a bit bigger.
> Fps a bit better but make it better and when i say minimise jarvis i mean this part of
> jarvis. Dont throw me out of the app! When i preview the hologram or actually ask by
> minimise i dont mean close. I mean make it smaller and put it into a corner of jarvis"*

> **⚠ SUPERSEDED — read §7.36 (`MK 45`) before this one.** Points **1, 2 and 3 below are the
> mechanism `MK 44` shipped and the user rejected**: it put the *whole window* in a corner of
> the *screen* (a 470 px panel at `+1436+693`, log column and typing bar folded away with
> `grid_forget`). His words were *"not like this! I said keep me inside of the app i mean
> looking at the grid and jarvis's ui! What i mean is for the moving circle to become smaller
> in the corner."* — "the corner **of jarvis**" is a corner **inside his panel**, and the panel
> itself never moves. `MK 45` deleted that mechanism (no `is_tucked`, `tuck_rect`, `_tuck()`,
> `_tuck_widgets`, `re_tuck`, `_untuck`, `_tuck_geo` or `TUCK_*` survives in the source) and
> replaced it with a paint-layout state. **Points 4 and 5 stand** — the bigger art
> (1286×962, indexed PNGs, `resample_photo`) is still what ships, and the fps rule "make each
> frame cheaper, never raise `hud_calm_fps` above 12" is the rule `MK 45` also followed.

**1. A minimise is now a *corner*, not a disappearance.** `MK 43`'s `_park()` shrank the
panel to `1x1` **off the screen** and left a "JARVIS - click" chip, which is precisely what
he read as being thrown out of his own app. The dash button, the spoken minimise and the
hologram's own `_hide_panel()` now all call **`_tuck()`**: the panel becomes a real,
readable little window in a corner of the screen — `tuck_rect()` returns
`(w, h, x, y, corner)` from `hud_tuck_corner` (**bottom right** by default; top left / top
right / bottom left too) and `hud_tuck_w` (**470 px**, clamped to 340–760, height always
`0.70 × width` so it stays a panel), kept `TUCK_EDGE = 14` px off the screen edge and
`TUCK_TASKBAR = 58` px off the bottom, and the sizes are clamped again against the actual
screen so a 340 px netbook still gets a whole panel instead of half of one off the edge.
`_tuck_widgets()` folds the log column and the typing bar away with `grid_forget` (they
come back exactly as they were, and a log you had switched off stays switched off), the
reactor HUD keeps painting, and the window is never hidden, never iconified, never
`ShowWindow`'d — `_hud_asleep()` therefore does **not** fire, so a minimised JARVIS is
still visible, still animating and still listening. Pressing the dash a second time (or
saying *"come back"`) is `_untuck()`, which restores the geometry he left from.
`_park()` survives for exactly one caller: the visibility self-test, which has to make the
panel genuinely vanish to prove the guard can find it.

**2. `full=` is the difference between "something took my corner" and "he asked for me".**
Every automatic raise (`attention()` from the guard, from a notification, from the hologram
finishing) restores the **corner** panel and stays quiet — no `focus_force`, no keyboard
taken — while an explicit *"come back"* raises with `attention(full=True)` and gives the
whole panel back. The distinction is written into the promise too: `tuck_status()` describes
the state that *is* (`minimise: I am the small panel in the bottom right (470x329 at
+1436+693) - press the dash or say 'come back' for the full one`), `tuck_plan()` describes
the move that is *about to happen*, and `hide_guard_status()` returns the corner line while
tucked so the panel's own status text can never claim he is hidden. `re_tuck()` moves an
already-tucked panel when the corner or the width changes in SETTINGS (apply_settings →
12345), and it leaves `_tuck_geo` — the remembered full size — alone. `toggle_fullscreen()`
on a tucked panel un-tucks instead of swapping fullscreen for windowed behind his back.

**3. The reply that promised the wrong panel — a race, found by the harness.** *"come
back"* used to post `attention(full=True)` with `self.app._ui_call(...)` and **then** ask
`is_tucked()` to decide its wording. On the real panel `_ui_call` only queues the work, so
the answer was read after the raise had already landed, and the same sentence promised the
full panel in one run and the corner one in the next. The state is read **before** the
queue now, and the corner name is captured with it: `I am still here - nothing closed. You
had me minimised in the bottom right of your screen, so I am bringing the full panel back.`
Same family as the `MK 41-1` lesson — a promise and the code that keeps it have to be read
together, and a reply that reads live state is a reply that can be wrong half the time.
10 English phrases (`minimize jarvis`, `minimise yourself`, `make yourself small`, `go to
the corner`, …) and Greek «ελαχιστοποίησε με» / «μίκρυνε το πάνελ» reach the same
`_on_minimize`; the whole minimise branch matches on `" key "` padding, so *"hide the log"*
cannot be swallowed by it.

**4. The picture is bigger, and it is still entirely on screen.** `MK 43` baked 1094×820;
`MK 44` bakes **1286×962** for every one of the 20 concepts — **+37.9 % pixels**, measured
by the harness (`img.width() > 1094 and img.height() > 820`), which on his 1920×1080 panel
fills `_screen_box()`'s 970 px height almost exactly instead of leaving a gap above and
below. Two rules keep the bigger frame honest: `_fit()` never **shrinks** a frame it can
draw at native size (its scale floor is `1.0`, not `0.55`), and `_place()` clamps the
window to `y = min(y, sh - ch)`, so the caption and the glowing base are on the screen
instead of below it. Verified on withdrawn Tk at 1920×1080 (window `1338x1044+291+36`,
bottom edge exactly 1080, picture still above centre), 1366×768 and 1536×864 at Windows
125 %, and 4K where the art is zoomed to 2572×1924 inside a 3784×2050 box.

**5. `fps a bit better but make it better` — bought twice, and `hud_calm_fps` never moved.**
It is **still 12** (four previous raises regressed this box). The wins came from making each
frame cheaper instead of more of them:
- *the corner panel paints a smaller HUD.* Under 900 px of canvas (`narrow`) the equalizer
  disappears, the tick count and arc count drop and the long date line goes: **35 motion
  items in 1.83 ms per frame** against **96 items in 4.39 ms** full width — 61 fewer items
  and a 2.4× cheaper repaint, measured on a real withdrawn canvas (`_mk44_test.py` §F).
- *the art decodes ~1.4× faster, losslessly.* Tk's own PNG reader is what costs on a spin,
  and `_mk43_gen_holo3d.py` now writes each frame as an **8-bit indexed PNG** (colour type
  3) whenever the frame's own colours fit a 256-entry palette. The palette is built from the
  pixels that frame contains, so it is **exact, not quantised** — a pixel-for-pixel re-bake
  and comparison of all 320 frames reports *PIXEL-EXACT: every re-baked frame is the same
  picture*. **300 of 320** frames are indexed; the 20 busier ones stay truecolour rather
  than be banded. Measured the way a hologram actually holds them: median **95.4 → 70.3 ms**
  per angle, a whole turn **1571 → 1182 ms**, the folder **10.0 → 6.9 MB**. On the run above:
  median 64.6 ms, worst 116.8 ms, 1201 ms for a turn — inside the 83 ms slot budget for all
  but a single cold angle, and a cached angle is free. A prefetch pass was considered and
  **not** written: once the decode itself got cheap, the extra machinery was not worth a
  second cache to invalidate on a drag.
- *and scaling now scales.* Python **3.14** turned `PhotoImage.zoom()` / `.subsample()` into
  `copy(...)` calls that **return a new image** instead of resizing in place, so every
  scaling branch in JARVIS had silently been a no-op on this machine — the hologram drew at
  native size whatever the display, and a browser preview asked to fit a small window got
  the full frame. `resample_photo(img, factor, zoom=)` is the one helper that is correct on
  both semantics, and all four call sites go through it.

`MK 44` is a new capability (a corner minimise is a new behaviour, not a patch), so the base
number rolls (§7.29 for the scheme); the boot line reads **"MK 44 fully operational.
Starting systems..."**. Verified by the invisible harness (`_mk44_test.py`, then deleted):
**219 checks, 0 failed** across nine sections — `tuck_rect` maths (four corners, clamps, NaN
and garbage widths, a 800×600 screen), the minimise state machine (dash cycle, double
minimise keeps the *original* size, `re_tuck`, `_apply_geometry` respecting a tucked panel,
the log column surviving the round trip, an automatic raise keeping the corner, a quiet
raise), the hidden/asleep truth table (`normal` and `tucked` are both visible and painting;
`parked` and `iconic` are both hidden and asleep), the hologram's `_hide_panel` /
`_restore_panel` verdicts, `_fit` / `_place` at six screen sizes, HUD item counts and real
Tk repaint cost, the command routing for 20+ phrases through the **real**
`CommandProcessor.handle`, the art contract in **all three** folders (320 PNGs +
`anchor.json`, every concept name backed by a real file, no silent fallback), the PNG colour
types and the decode budgets, and the live `config.json` compared byte-for-byte before and
after. *Nothing was ever mapped*: the root stays withdrawn at `+32000+32000`, no camera is
opened, no hand frame is fed.

### 7.36 "Keep me inside of the app — I mean the *moving circle* in the corner. And the camera tanks the fps COMPLETELY" (`MK 45`)

The correction, verbatim:

> *"not like this! I said keep me inside of the app i mean looking at the grid and jarvis's
> ui! What i mean is for the moving circle to become smaller in the corner. That simple.
> About the fps. A bit better but the camera tanks it COMPELETELY!"*

Two halves, and the first one is a mechanism deleted rather than patched.

**1. A minimise is a *paint layout*, not a window state.** `self._compact` is the whole of
it. The window keeps the geometry it has — fullscreen stays fullscreen — and no `geometry()`
call, no `grid_forget`, no `withdraw`, no `ShowWindow` is involved, so there is no window
change left that could throw him out of his app. What moves is the reactor: the rings, arcs,
ticks and glow layers shrink and re-place themselves into a corner **of the canvas** while the
grid (64 cached lines), the corner brackets, the SYSTEM STATUS block, the clock strip, the
latest-transmission lines and the log column all stay exactly where they were drawn. The
shrinking is proportional — `compact_box()` returns `base = r / 2.05` because the outermost
ring is `base * 2.05` in the wide layout too — so the small circle is the same machine as the
big one, not a second drawing that happens to be smaller.

`compact_box(w, h)` fits the circle into a **band** rather than into the canvas, because
"keep me inside of the app" means the circle must not sit on the things that make it his app:

| Constant | px | Why it is reserved |
|---|---|---|
| `COMPACT_EDGE` | 26 | never flush against the edge of the panel (scaled to `max(6, w//70)` on a small canvas) |
| `COMPACT_TOP` | 132 | the clock, date, state word and badges across the top — a **top** corner starts below it |
| `COMPACT_BOTTOM` | 112 | "LATEST TRANSMISSION" plus its four reply lines — a **bottom** corner stops above them |
| `COMPACT_STATS_W` | 236 | the SYSTEM STATUS block — the **top left** corner starts to the right of it |

`hud_tuck_corner` picks the corner (default **bottom right**; top left / top right / bottom
left too) and `hud_tuck_w` the circle's own width, now sanitised to `COMPACT_MIN_W 140` …
`COMPACT_MAX_W 620`, with a floor of `r = 30 px` so a canvas that offers neither the band nor
the width still gets a circle instead of a clipped arc. `is_compact()`, `compact_corner()`,
`compact_size()`, `compact_plan()` and `compact_status()` read only `self.app.cfg` — **no Tk
call** — because a spoken *"minimise jarvis"* answers on a worker thread, and `winfo_*` there
raises *'main thread is not in main loop'*.

**2. `narrow` and `lean` are no longer the same idea.** `MK 44` conflated them because its
minimise really was a small window. Now `narrow = w < 900` drives the **text layout** only,
and `lean = narrow or compact` drives the **item-count saving** (three arcs instead of five,
24 ticks, two glow rings, no equalizer). A corner minimise keeps the wide text layout on
purpose — the status block and the clock must not reflow, that *is* the app he is looking at —
while still paying for the cheaper HUD. Measured on a real withdrawn canvas at 1920×1080
(window redirected off screen, `canvas realized at 1483x1019`):

| | items | motion frame | full expose |
|---|---|---|---|
| reactor in the corner | **35 dyn** + 25 txt + 64 grid | **0.70 ms** | 17.89 ms |
| reactor in the middle | **96 dyn** + 25 txt | **2.37 ms** | 22.60 ms |

61 fewer moving items and a **3.4× cheaper motion frame** — the frame the Tk thread pays at
`hud_calm_fps` twelve times a second, the same thread the hand dot moves on. Timed with
`_hud_text_dirty` forced off so it is the frame a running panel actually paints; the expose
is measured separately, because folding `update_idletasks()` into the timer made the corner
look *slower* (24.97 vs 22.50 ms) and that number was wrong, not the code. `hud_calm_fps` is
**still 12** — this is the fifth reminder: it regressed at 15 in `r38`, at 16 in `r40` and at
16 in `r41` on this machine, so fps work cuts per-frame cost and never raises the clock.

**3. Everything that promises the minimise now describes a circle.** The dash button, the
spoken command and `Hologram._hide_panel()` all route to `_enter_compact()`, and the
hologram's `_restore_panel()` only undoes it when `_compacted_by_holo` says *it* did the
minimise — a panel he minimised himself stays minimised when the picture goes away, and the
restore is quiet (no raise, no focus). `_on_minimize()` toggles: press the dash again and the
big reactor comes back to the middle. The voice branch is toggle-aware too and says which way
it went (*"Minimised - I am the small circle in the bottom right of your panel, 470 pixels
across now, in the same window, still listening."* / *"Back to the big reactor in the middle
of the panel - it was already the small circle in the bottom right, so saying it again
swapped it."*). Vocabulary: 13 English phrases (`minimize jarvis`, `minimise yourself`, `make
the circle small`, `small circle`, `put yourself in the corner`, …) plus Greek
«μίκρυνε τον κύκλο», all through the real `CommandProcessor.handle`, and the branch still
matches on `" key "` padding so *"hide the log"* cannot be swallowed. `re_compact()` moves a
live corner reactor the moment SETTINGS changes the corner or the width, and
`compact_status()` is the line under **MINIMISED REACTOR** in SETTINGS, which states the state
that *is* rather than the one that is about to happen. `_park()` survives for exactly one
caller, `test_visibility_guard`, which must make the panel genuinely vanish to prove the
visibility guard can find it. The MK 44 race lesson is applied here as well:
`is_compact()` and `compact_plan()` are sampled **before** `_ui_call` queues the work, so the
reply can never promise the opposite of what the paint did.

**4. The camera finally stops taxing the frame rate.** This was the honest answer to *"the
camera tanks it COMPELETELY"*: JARVIS asked the webcam for **30 fps** and then, by default,
let the hand model look **20** times a second, so the pipeline was reading, colour-converting
and discarding most of what arrived. Three changes, all measurable:
- **`_camera_fps_target(cfg)`** now asks for what the model can use: `looks × 1.5`, floored
  at 8 and capped at 30 — `hand_detect_fps 12` ⇒ ask for **18**, not 30. `0` on the look knob
  means *"every frame"*, where every frame is used and there is nothing to save, so that path
  returns 30 (the first cut of this function mapped `0` to the default and asked for 18, which
  a failing check caught — an uncapped detector must not make the camera lazy).
- **`hand_detect_fps` default 20 → 12** in `DEFAULT_CONFIG` **and in every shipped `config.json`
  copy** (dev and `JARVISBUND` — a third copy in `JARVIS-EXP` was swept too, before that folder was
  retired at `MK 85`), because a saved value always beats a new default
  (§7.34, point 7 is that lesson) — a default change without the sweep is a no-op on the
  user's machine.
- **`hand_camera_fps`** is a new knob: *⚙ SETTINGS → Hand tracking → "Camera frames I ask
  for"*, `0…30` with **0 = follow my model rate**, and it is in the list of keys that make
  `apply_settings` call `hand.restart()` — an APPLY that did not reopen the camera would
  silently do nothing. `_negotiate_rate()`'s floor is now clamped to the ask, so a 12-look
  config no longer probes the shutter for a 20 fps it never intended to use.

The health lines tell the story back: `cam_status()` reads `camera: following your hand |
delivers 18 fps, asked 18 (0 = follows my model rate), dot gets 12 fps …`, and
`camera_verdict()` gained a clause that names the exact fix — *"`VERDICT:` the camera is told
to send 30 frames a second but the hand model only ever looks 12 times, so about 18 of them a
second are read, converted and thrown away for nothing. Set 'Camera frames I ask for' to 0 and
keep 'Model looks a second' at 12, then APPLY."* Nothing about the camera was hidden or turned
off to win the number — `hand_tracking` is still opt-in, the 4 s deferred start and the
pause-while-SETTINGS-is-up from `MK 42` still stand.

**5. Verified by the invisible harness** (`_mk45_test.py`, then deleted): **100 checks, 0
failed**. It first asserts the rejected mechanism is *gone* (`is_tucked`, `tuck_rect`,
`_tuck_widgets`, `re_tuck`, `_untuck`, `tuck_status(`, `tuck_plan`, `_tuck_geo`, `TUCK_` do
not appear in the source), then the `compact_box` maths for four corners, tiny and garbage
canvases and a nonsense corner; that a minimise **writes no geometry at all** and leaves the
window's geometry string byte-identical; the dash double-toggle; the measured item counts and
real Tk repaint costs above; `re_compact` / `compact_status` / `compact_plan` wording; the
voice routings through the real `handle()` including the Greek alias; the hologram's
hide/restore pairing including "already minimised"; `_camera_fps_target` (18 from 12 looks, the
8 floor, the 30 ceiling, an explicit knob honoured, detect 0 → 30, NaN and garbage safe);
`_negotiate_rate` no longer fighting a lower ask; APPLY reopening the camera for both new
knobs; and the two status strings. *Nothing was ever mapped*: the root is redirected to
`+4200+400` and `withdraw()`n at birth, `tk.Toplevel` is wrapped the same way, only
`update_idletasks()` is ever called (never `update()`, so no `after` timer can fire),
`_stay_visible_guard`, `reveal_taskbar`, `_make_no_activate`, `attention` and `bring_back` are
stubbed into recorders, `hand.start()` is never reached and no camera is opened. Asserting on
the recorded `("attention", False, True, True)` tuple instead of letting a queued lambda run is
deliberate — a harness that calls `focus_force` steals the user's keyboard while he is working,
which is the exact complaint he has raised twice. The live `config.json` was compared
byte-for-byte before and after: untouched.

### 7.37 "What are the holograms you have available????" — he could not answer his own question (`MK 45-1`)

He typed the one question the hologram makes easy and got back
`AI brain unreachable: the read operation timed out - falling back to built-in skills` and then
**"I did not recognize that command"** — while 320 PNGs were sitting in a folder on his own disk.
Two separate faults, both fixed:

1. **No built-in route existed.** The hologram commands were switch/show/hide/rotate and the
   `hologram_concept()` triggers for *naming* a machine. "Which ones do you have?" matched none of
   them, so it fell through to the brain (step 13 of `handle()`), and when the brain timed out the
   canned miss answered in its place. `MK 45-1` adds it as a **built-in skill**, and built-in
   branches run *before* the brain, so the answer works with the network down.
2. **The answer was read from the wrong place.** `HOLOGRAM_CONCEPTS` says what the code *could*
   show; it does not say what the machine *has*. New `hologram_inventory()` (next to
   `hologram_dir()`) lists the folder and strips the `_rNN` angle suffixes, returning
   `(folder, [(concept, [art present])], {art: png count}, total pngs)`. So a stick whose folder was
   copied by hand reports what survived the copy, and a missing folder says **"my hologram folder
   is empty — I looked in `…\hologram`"** instead of inventing a list.

The reply he gets now, verbatim from the harness:

> I keep 20 machines in `…\hologram` — 320 pictures at 16 angle(s) each, so any one of them can
> turn on your screen. Ask with any of these words and you get that part lit up: laptop, cpu, gpu,
> ram, storage, network, battery, temp, clock, weather, music, display, keyboard, ports, os, mic,
> camera, board. Saying "how are my specs running" walks a full scan through 9 of them in a row.

If `hologram_enabled` is off — which is how JARVISBUND ships — the same answer ends with *"The
hologram is switched off right now — say 'hologram on' or tick it in Settings and they light up."*
The pictures ship either way; only the switch differs.

Matching rules, all inherited the hard way:

- **Whole word, bounded gap.** `_HOLO_LIST_RX` needs `hologram(s)` within three words of
  `what / which / all / every / any / available / list / how many / number of`, or the other order
  with `you have / you got / do you have / are there / available / list`. That is the `MK 41-1`
  lesson ("hologram" ate the *log* command because a bare `in text` test saw a substring) applied
  to the receiving side, and the three-word bound is what keeps **"what time is it on the
  hologram"** a time question.
- **A named part is not an index question.** `hologram_list_question()` returns False whenever
  `hologram_concept()` finds a part, so *"which hologram shows my temperature"* still gets the
  temperature readout *and* the heatsink, not a catalogue.
- **No window, no action.** The route returns `(text, None)`. Asking what exists must never put
  something on the screen — that is what **show me the hologram** is for.
- **Discovery.** `help` (English and Greek) now says to ask it, and six Greek phrases route there:
  *«τι ολογράμματα έχεις»*, *«ποια ολογράμματα έχεις»*, *«πόσα ολογράμματα έχεις»*,
  *«κατάλογος ολογραμμάτων»*, *«διαθέσιμα ολογράμματα»*, *«τι ολογράμματα μπορώ να δω»*.

**The Settings line got honest at the same time.** `Hologram.status_text()` used to report the
number of *base* files (20) as "20 pictures" while the folder holds 320. It now reads
`hologram: on, 20 machine(s), 19 question(s) answerable by name, 320 picture(s) at 16 angle(s) each
in <folder>, screen-sized 1286x962, window up/idle, spin 90 deg/s for 14 s, readout 20 line(s)` —
and when the feature is off it still counts the art
(`hologram: off - 20 machine(s), 320 picture(s) at 16 angle(s) each in …`) so an owner can see that
the pictures arrived even though nothing is switched on.

**Verified by the invisible harness** (`_mk451_test.py`, then deleted): **100 checks, 0 failed**.
It counts the folder maths on a synthetic set (36 files across 4 machines with ragged angle depth,
plus `anchor.json` and a `.txt` that must be ignored), then against the real art folder (20
machines × 16 angles = 320, every machine the same depth, 19 concepts wired, and the exact 18 words
that work); it proves an **empty** folder answers honestly and names the path; that the answer
carries no action; the off-switch sentence; **16 non-hijack sentences** run through the real
`handle()` (`show me the hologram`, `preview the hologram`, `hologram on/off`, `hide the hologram`,
`rotate the hologram`, `turn the hologram to the left`, `spin the hologram faster`, `what time is it
on the hologram`, `which hologram shows my temperature`, `how are my specs running`, `what is my cpu
doing`, the two log sentences, `help`, `how many cores does my cpu have`); a 12-yes / 11-no
predicate table; all six Greek routes including one with the wake word attached; the `help`/`HELP_TEXT_EL`
pairing still mapping; and that `hud_calm_fps` and `hand_detect_fps` are **still 12** and the
hologram default is still off — this build touched no paint clock and no camera setting. Nothing was
ever mapped: no `JarvisUI` is constructed at all (a fake `ui`/`hologram` is injected), `attention`,
`bring_back`, `open_settings`, `run`, `Hologram.show/_open_win/_place` and `tkinter.Tk/Toplevel` are
stubbed into raisers that would have failed the run, `cp._wikipedia` is stubbed so nothing can reach
the network, `APP_DIR`/`CONFIG_FILE` point at a temp folder, and the live `config.json` compared
byte-for-byte before and after: untouched.

### 7.38 "I got some images for you to base off the holograms" (`MK 46`)

He sent two pictures. One was a four-panel collage: a **faceted low-poly pointing hand** in cyan on
navy, an **amber waveform over a blue grid** inside HUD brackets, a circuit-board macro with one
glowing CPU square, and an AR crowd view where every face carries a **square targeting reticle**.
The second was a **low-poly wireframe head** in blue, with bright dots on every vertex. Asked which
job he meant, he picked *both*: restyle everything he already has **and** build the subjects the
pictures themselves show.

**The 20 machines were restyled, not redrawn.** `_mk43_gen_holo3d.py` gained four things and kept
its geometry, its hole-punch order and its anchors exactly as they were:

* `facetise()` splits every projected panel into triangles from its first vertex and beads the
  corners with `node()` — the reference's "mesh made of visible vertices" look, in one call;
* circuit traces on the base plate, so the deck reads as the board macro rather than an empty tray;
* `reticle()` / `bracket()` targeting squares and a HUD border over the scene, like the AR faces;
* a dim navy glow (`SLATE`, `(8, 26, 42)`) wherever a surface must stay *visible* — because pure
  black is the colour `jarvis.py` keys out through `-transparentcolor`, so a visible panel can never
  be `#000000`. Same rule that has made the readout shadow `#04101a` since `MK 43`.

**Three subjects stand on their own projector base** rather than inside the laptop: `hand` (his hand
tracking), `head`, shown as **AI BRAIN**, and `voice`, shown as **VOICE INPUT** — an amber waveform
on a grid, the one picture of the four that is not a machine. Each is its own model at its own size
(`hand` 822×922, `head` 822×946, `voice` 958×962) on a 16-angle pedestal, so **23 concepts × 16
angles = 368 pictures**. Their readouts are made only of cached state, so a hologram can never cost
a syscall on the Tk thread: `HAND off|live|waking` + `LOOKS n per s`, `BRAIN <provider>`, and
`LISTEN <backend>` + `WAKE <wake word>` + `SPEAK <voice>`.

**They were appended LAST to `_HOLO_TRIGGERS`, on purpose.** The table is first-hit-wins, so
*"how is my hand camera doing"* still gets the **camera** readout that sits above them, and none of
the three can steal a machine part. The routing list grew to match (`display, keyboard, ports, os,
mic, camera, board, hand, brain, voice`) and keeps its verb guard, so *"open the camera"* is still an
app command rather than a hologram. Six Greek phrases join them (*«δείξε το χέρι μου»*,
*«δείξε το ολόγραμμα του χεριού»*, *«δείξε το κεφάλι μου»*, *«δείξε τον εγκέφαλό σου»*,
*«δείξε τη φωνή μου»*, *«δείξε το ολόγραμμα της φωνής»*), and `help` now names all three.

**The restyle nearly buried the numbers, and measurement caught it.** The live readout prints
downward from the anchor in `anchor.json`, which for a machine is the centre of its punched
cutaway — a window that used to be black glass with thin wire in it. Once the same window carried
filled facets and a **white vertex bead on every corner**, the numbers were printing on top of the
model. Decoding the baked PNGs with zlib only (no window, no Tk, no camera) and histogramming the
band the readout actually occupies:

| frame | what was under the text |
|---|---|
| `laptop` k0, `board` k0 | only **33%** of the band was one colour, brightest pixel summed to **765** (pure white) |
| `music` k0 / `keyboard` k0 | 67% / 69% clean — the floating insert sat straight across it |
| `cpu` k0, `ram` k0, `storage` k0 | 100% clean, brightest 0 (their cutaway really is empty) |

Two fixes, both in the generator, neither of them a compromise on the look:

1. **No vertex bead inside the readout band.** `readout_band(fx, fy)` computes the rectangle
   `jarvis.py` prints in — ±12% of the width around the anchor, from 0.3% below it to 8.9% below,
   which is the first line's centre at `+2.0%·h`, three lines at a `2.6%` pitch and glyphs `1.7%`
   tall, generously padded — and `node()` returns early inside it. The beads are the whole low-poly
   idea *everywhere else*; under a number they are just a speck.
2. **The parts float in the upper half of the window.** `INS_SCALE = 0.86` and `INS_LIFT = 0.13`
   shrink each insert about the cutaway's centre and raise it, so a keyboard or a speaker hangs
   above its own readout instead of across it. This is what `_draw_readout`'s docstring always
   claimed ("the lit part floats in the middle of the cutaway, so the readout starts just under it")
   and `MK 46` finally made true.

After the change **every one of the 23 concepts prints on a clean ground**: measured from the front,
all 20 machines' bands are **100% one colour — pure see-through black** — and the three
free-standing holograms are **100% the navy telemetry slate**, with nothing brighter than sum 171 in
any of them. At a turned yaw (`k8`) the bottom few rows of a machine's band fall off the punched
window onto the deck's own facet shade (sum 158), which is exactly what `MK 43` did and is still a
dark ground rather than a lit wire. The slate belongs to the viewer, not to the object, so the three
objects keep a fixed `0.5, 0.782` anchor at every angle while a machine's moves with its cutaway —
`anchor_for()` records both in the same `hole` field `MK 43` invented, so `jarvis.py` needed no
format change.

**The diagnostics stopped calling a hand a machine.** `Hologram.status_text()` counts *holograms*,
not *machines*: `hologram: on, 23 hologram(s), 22 question(s) answerable by name, 368 picture(s) at
16 angle(s) each in <folder>, screen-sized 1286x962, window up/idle, spin 90 deg/s for 14 s, readout
23 line(s)`. And the built-in *"what holograms do you have"* answer (`MK 45-1`) now names the three
that stand alone: *"... **hand, brain and voice** stand on their own projector base rather than
inside the machine."* — derived from the folder, so it says it only when their PNGs are really there.

**Verified by the invisible harness** (`_mk46_test.py`, then deleted): **117 checks, 0 failures**.
It runs the real `handle()` over every new sentence and every near-miss (*"how is my hand camera
doing"* → camera, *"open the camera"* → the app branch with nothing launched, *"what is my cpu
doing"* → cpu, *"show my brain"* → brain, the two `MK 41-1` log sentences, `help`, the inventory
question), proves each of the three new concepts resolves to art and to a `_holo:` action only when
enabled *and* present, checks every new readout line against a fake app and against an **empty** one
(a missing subsystem yields `None`, never a zero), folds all six Greek phrases, and re-checks the
`MK 45-1` non-hijack table. A separate file-based pass (`_mk46_anchor_check.py`) decodes the baked
art for all 23 concepts and asserts the band is one dark ground with nothing bright in it, that
`anchor.json` carries 16 angles per concept, and that the three slate anchors do not move as the
object turns. Nothing was ever mapped: `tkinter.Tk/Toplevel`, `Hologram.show/_open_win/_tick/hide`,
`JarvisApp.attention/bring_back/open_settings/run` and `HandControl.start` are class-level stubs
that raise, `APP_DIR`/`CONFIG_FILE` point at a temp folder, and the live `config.json` compared
byte-for-byte before and after: untouched. `hud_calm_fps` is **still 12**, `hand_detect_fps` **still
12**, and `MK 46` adds **no new config keys**, so no config sweep was needed.

### 7.39 "This picture is exactly my vision of how all of the holograms should look like" (`MK 47`)

He sent a third picture: a **plexus laptop**. No solid panel anywhere in it — the body is a dense
network of *thin azure lines only*, with glowing blue vertex beads of varying size, the lid's screen
left **empty** inside its mesh frame, a soft dark-teal radial glow behind the object, and particle
dust drifting around it with faint constellation links. *"This picture is exactly my vision of how
all of the holograms should look like."* So `MK 47` took the low-poly renderer apart and rebuilt it
around one rule: **a face is a net of lines with a bead where they meet, and nothing in between.**

**The whole look is one function.** `plexus(buf, sp, a, seed, ink)` takes a projected polygon, lays a
lattice over its bounding box at `PLEX = 30` px, throws out every point that fails an even-odd
`_inside()` test against the polygon, and links each survivor to its right neighbour, its lower one
and one diagonal — which is what turns a regular grid into the reference's irregular triangles. The
jitter comes from `_rand(i, j, seed)`, a hash of the cell's own coordinates, so a point belongs to
the same place *on the model* in all 16 angles and the mesh does not boil while it turns. Depth,
which `MK 46` carried in its fills, is now carried in alpha alone: `shade()` from camera distance and
`gain()` from the colour a face used to be painted with, so a bright die still reads brighter than
the dark package it sits on. `draw_shell`, `draw_object`, `draw_insert`, `lid_frame` and the
pedestal's deck all call it; `fill_poly` survives exactly once, to punch the cutaway with `KEY`.

**The palette had to shrink for the picture to stay cheap.** An unquantised `0.55 + 0.45 * rand`
gives each of the ~2000 segments its own brightness, each brightness combines with every colour it
crosses, and a frame ends up holding **4400 distinct pixels** — which the indexed PNG writer then
collapses at a tenth of a second a bake, and a *bigger* file is what Tk has to inflate every quarter
turn. Three moves, all measured:

| change | colours in `laptop` k0 | file |
|---|---|---|
| `MK 46` baseline, filled facets | ~4400 | 95.4 ms/angle to decode |
| ambience **replaced** rather than added to (`px_add` checks `FIELD_COLOURS` first) | 2135 | 90 KB |
| every alpha snapped to eighths at that one write point | **969** | **83 KB** |

The glow behind the object is computed on an 8 px block grid at 16 steps instead of per pixel: a
dithered gradient is the one thing PNG cannot compress, and per-pixel noise doubled every file
(37 KB → 208 KB) before this.

**The band contract grew a second clause.** `MK 46` only had to hide the vertex *beads* from the
rectangle the live numbers print in, because its mesh was one diagonal per panel. A plexus puts two
or three hundred short segments through the same rectangle, and a hairline shearing across a digit is
exactly as unreadable as a bead on top of it — so `gseg()` Liang-Barsky-clips any segment against the
band, `polyline()` now routes *every* call through it (outlines and halos included) and `draw_dust()`
skips it. Then the first real measurement came back with **168 problems**, and it turned out to be
two different bugs wearing one symptom:

* a bead's four halo pixels and a line's own thickness reach *past* the coordinates they were given,
  so a bead centred one pixel outside the band still painted inside it → `BAND_PAD = 4`, applied in
  both `node()` and `_band_span()`;
* the telemetry slate was a fixed rectangle that merely *happened* to sit near the band, and was
  4 px shorter than it, leaving a strip of pedestal mesh above and below the digits → `slate_rect()`
  is now derived from `readout_band()` and padded, so the panel can never be smaller than the text.

**What "clean" means was the last thing to be fixed.** Re-measured, the machines still showed a
brightest band pixel of `(6, 29, 42)` — and that is not art, it is `FIELD` level 10, the ambience
showing where the band reaches past the punched cutaway. The check now measures **excess over the
band's own backing** (black for a machine, `SLATE` for a free-standing hologram) with the floor at
90, because the glow peaks at `(10, 44, 64)` while the dimmest mesh line is `MID` at half alpha. All
368 frames: **`PROBLEMS: none`**, and the three objects come back at exactly **0**.

**The amber is gone and so are the reticles.** The waveform unified to azure with everything else,
`reticle()` / `hud_border()` / `draw_traces()` / `facetise()` / `blend_poly()` / `lid_grid()` were
deleted rather than left behind, and the lid's screen is now genuinely open: `lid_frame()` nets only
the four border bands so the glow shows through the middle, which is the reference's single loudest
statement about a screen. The pedestal's deck got netted too, at half brightness — a base that
competes with the thing standing on it is a mistake he notices as soon as he looks away.

**`jarvis.py` did not change. That is the headline.** Same 23 concepts, same 16 angles, same
`anchor.json` with its `hole` field, same pure black as the see-through cutaway, so a total restyle
shipped as art files only and the consumer never noticed. The one edit is the `BUILD` stamp.

**The bake costs what it costs, and it is bounded**: 368 pictures, 27.6 MB per folder, **434 s**
end to end, 0.25-0.55 s to render a frame and 0.2-0.5 s to write it, every frame still indexed.

**Verified invisible, as always.** `_mk47_band_check.py` decodes the baked PNGs back to pixels with
zlib only and reports the brightest thing in each band per concept; `_mk47_test.py` runs **101
checks, 0 failures** — the 23×16 file inventory in all three folders, every frame's IHDR proven
8-bit indexed, `anchor.json`'s canvas compared against a live `layout()` for each concept, the
generator's own source asserted (only one `fill_poly` call site and it is the `KEY` punch; `plexus`
present in all five draw paths; the deleted era absent; `BAND_PAD` in both clip functions), a frame
rendered twice for bit-identical determinism, mesh coverage measured as *lines over open space*
rather than "not black" so the ambience cannot fake the number, the band re-checked on 115 renders,
22 routing sentences, the inventory question and its non-hijack negatives, the `MK 41-1` `log` /
`hologram` collision, and the jarvis↔bake contract (`HOLO_SPIN_STEPS == YAWS == 16`, no orphan art,
no unreachable art, the hologram window still gets `_make_no_activate`). `tkinter`, `Hologram.show`,
`_open_win`, `_tick`, `hide` and `JarvisApp.attention/bring_back/focus_force/raise_above` are
class-level stubs that raise, `APP_DIR`/`CONFIG_FILE` point at a temp folder, and the live
`config.json` is md5-compared before and after: untouched. `hud_calm_fps` is **still 12**,
`hand_detect_fps` **still 12**, and `MK 47` adds **no new config keys**, so no config sweep was
needed.

### 7.40 "I basically want them heavily inspired by the iron man movies" (`MK 48`)

`MK 47` settled what a hologram is *made of*. This one settles what it *stands on*. He sent five
pictures: a plexus car floating over a projector pad with concentric rings, a grid floor and a bright
beam cone rising out of the pad's centre, with thin vertical telemetry pins topped by small line icons
(battery, wifi, lock, phone, map-pin) and dust drifting through the light; a plexus globe over a flat
plate with the same cone and rays radiating off it; the `Iron Man 2` workshop head with thin-line
schematic fragments floating beside it; a flat HUD schematic board with corner brackets, circular
dials, gauges, data tables, tick marks and a big corner number; and the wide workshop shot, where
wireframe vehicles sit under floating rectangular HUD data panels. *"I basically want them heavily
inspired by the iron man movies."*

So `MK 48` builds the **stage** — the furniture that is in every one of those pictures and in none of
the models:

| piece | what it is |
|---|---|
| `draw_cone()` | the projector: a bright lamp bead at the pad's centre, a glowing waist ring, 10 beam lines rising to the subject and 9 longer rays splashing out to the floor |
| `draw_pins()` | the telemetry pins — a thin vertical line at each edge of the frame, a foot tick, a bead where it lands, and a hand-drawn icon above it (battery, wifi, lock, phone) |
| `_hud_panel()` | two floating schematic boards at 14.5 % and 85.5 % of the width: a frame with four corner brackets, a header rule, three text lines, a separator, two more, a five-tick row, a 12-sided dial with a needle and a small bar chart |
| `draw_hud_frame()` | corner brackets on the canvas itself plus a tick ruler across the top, tall every fifth mark — the "big corner number" framing from the reference board |

**Rule one: the stage does not turn.** A projector, its pins and its HUD boards belong to the room,
not to the object, so every piece of it is either pure screen space or projected at **yaw 0**
(`project(P(0, -0.04, 0), 0)` for the lamp). That is what keeps a spinning hologram from boiling its
own furniture — 16 angles of a lattice that re-jitters every frame is exactly the flicker he would
notice first.

**Rule two: the stage obeys the band contract.** Every new segment goes through `gseg()`,
`polyline()`, `node()` or `glow()` and never through a raw `line()`, so a beam, a pin or a panel that
happens to cross the rectangle where the live numbers print is Liang-Barsky-clipped away from it.
The test asserts this against the generator's own source, function by function.

**The subjects had to float for the beam to exist.** The hand, the head and the waveform used to stand
*on* the pad, which left the cone nowhere to be visible, so `OBJ_LIFT = 0.22` now raises them clear of
it — applied in `draw_object()` and in `object_points()`, so `layout()` re-crops the canvases around
the float (hand 822×922 → **772×960**, head → **748×962**, voice → **900×962**) and nothing is
clipped. The cone's top stops at `OBJ_LIFT - 0.06`, i.e. just under the subject, which is the gap the
reference pictures spend all their light on.

**`jarvis.py` still did not change.** Same 23 concepts, same 16 angles, same `anchor.json` (the machine
holes are unchanged and an object's anchor is a fixed constant), same pure black as the see-through
cutaway, no new config keys. The one edit is the `BUILD` stamp — a total change of scene shipped as art
files only, for the second build running.

**The bake grew, measurably and within budget**: 368 pictures, **28.3 MB** per folder (was 27.6),
**649 s** end to end (was 434 — the cone, the pins and the two panels are ~1200 extra clipped segments
a frame), `laptop` k0 at **986** distinct colours and **85 KB** (was 969 / 83 KB), every frame still
indexed PNG. That is the whole cost of the stage; Tk inflates one 85 KB frame per quarter turn exactly
as before.

**Verified invisible, as always.** `_mk48_test.py` runs **1539 checks, 0 failures** — the 23×16 file
inventory in all three folders, every frame's IHDR proven 8-bit indexed, `anchor.json`'s canvas
compared against a live `layout()` per concept, the generator's own source asserted (only one
`fill_poly` call site and it is the `KEY` punch; `plexus` still in all five draw paths; the `MK 46` era
still absent; `BAND_PAD` in both clip functions; `render()` calls `draw_cone` **before**
`draw_pedestal` so the beam is behind what stands in it; `_lift` in both object paths; every stage
helper free of a raw `line(buf` call; the lamp projected at yaw 0), a frame rendered twice for
bit-identical determinism, mesh coverage measured as lines over open space, the readout band
re-measured on all **368 baked frames plus two live renders** against its own backing, 23 routing
sentences including the Greek ones through `translate_command()`, the inventory question and its
non-hijack negatives, the `_holo` gate in all three states, five `handle()` sentences proven to return
the 2-tuple `(text, action)`, and the jarvis↔bake contract. `tkinter`, `Hologram.show/_open_win/_tick/
hide` and `JarvisApp.attention/bring_back/focus_force/raise_above/show` are class-level stubs that
raise, `APP_DIR`/`CONFIG_FILE` point at a temp folder, and the live `config.json` is md5-compared
before and after: untouched. `hud_calm_fps` is **still 12** and `hand_detect_fps` **still 12**.

### 7.41 "They feel a little budget — and the laptop deck is empty" (`MK 49`)

One sentence, two complaints: *"They are ok but not quite the resoloution i want. They feel a little
'budget' try and when you show the laptop on any hologram show the keyboard because it is empty and it
is really weird."* Both were real, and neither was blur.

**The deck was empty because the readout lived in it.** Since `MK 43` the live numbers printed inside a
see-through window punched through the laptop's base — genuinely transparent, genuinely readable, and
exactly the rectangle where a keyboard belongs. He looked at his hologram laptop and saw a black void
where the keys should be.

**"Budget" was the mesh, not the size.** `_fit()` shows a 962 px-tall frame at native 1:1 on his
1920×1080 panel (taller art would be subsampled, bigger would be blocky-zoomed), so the picture was
already as sharp as the screen can show. What read as cheap was the plexus lattice: at `PLEX = 30` the
model carried ~41 cells across, and large faces of near-empty net between them.

So `MK 49` moves the numbers out, puts the keyboard back, and closes the net:

| piece | what it does |
|---|---|
| `PLATE_STRIP = 130` in `layout()` | a strip of canvas reserved **under** every projection; the model is sized to `MAX_H - PLATE_STRIP` and the plate hangs off the model's bottom (`PLATE_FY`), in the same place at all 16 yaws because it belongs to the viewer, not the subject |
| `draw_plate()` | the plate itself: keyed out to pure black on the 20 machines (the desktop shows through exactly where the digits print), `SLATE` glass on hand/head/voice, with a deliberately quiet frame — edge lines, corner brackets, top ticks, a lead line to the model, two crosshairs — painted **last**, over anything that reached its strip |
| `deck_keys()` / `deck_polys()` / `draw_deck()` | the keyboard: 5 rows × 14 caps, a bottom span row with a 7-unit spacebar, and a trackpad, drawn as glowing outlines on the deck of every machine; the deck's own lattice is dimmed (`_SHELL_LIT[PLATE] 1.0 → 0.5`) so the caps read |
| `PLEX 30 → 22`, `PLEX_JIT 0.60` | ~48 cells across the model instead of 41 — denser even though the model is 14 % smaller, which is the price of the strip; the lid opening also carries a whisper of web (`_SHELL_LIT[SCREEN] 0.16`) so an open lid is not a void |
| `FLOAT_Y = BASE_T + 0.46`, `gain × 1.45`, CORE ink | the lit part now floats **above** the keys, brighter than before, so the thing each hologram is about never hides behind the keyboard |

**The anchor contract changed key, not shape.** `anchor.json` now records the plate centre under
`"plate"` — one fraction pair, identical at all 16 yaws, per concept. `jarvis.py` reads `"plate"` and
falls back to `"hole"` when a folder predates `MK 49`, so stale art next to a new jarvis still prints
its numbers where its own picture expects them instead of going silent. The readout's own metrics
(size `fh×0.017`, pitch `fh×0.026`, first line `fh×0.020` under the anchor) were measured against the
plate at every canvas height: three lines land inside the frame with room to spare, down to the
narrowest subject.

**The band contract grew a plate.** `BAND` is now set for **all** 23 concepts (the objects included),
so no mesh line, beam or dust mote can enter the strip; `draw_plate()` switches the band off only for
its own frame, because the frame is the one thing allowed to stand on the band's edge, and its
`px_fill` overpaints whatever reached the strip before it.

**Measured, not felt**: 368 pictures, **40.9 MB** per folder (was 28.3), **601 s** end to end (was 649 —
the denser lattice costs per segment what the smaller model saves), `laptop` k0 at **126 KB** and every
frame collapsed to the 255-colour indexed palette (was 85 KB / 986 raw colours), canvases 1110×962 for
the machines (was 1286×962) and 668/648/778×962 for hand/head/voice — all still inside the 972 px
screen box, so `_fit` still shows them native.

**`jarvis.py` changed by one word and a stamp** — `_anchors_map()` reads `"plate"` (with the `"hole"`
fallback) and `BUILD` is `MK 49`. A third art-only ship in a row would have been nicer, but a renamed
anchor key is the honest minimum for a readout that moved house.

**Verified invisible, as always.** `_mk49_test.py` runs **1498 checks, 0 failures**: the generator's
source asserted function-by-function (only `line/polyline/gseg/bracket/crosshair` may touch the raw
pixel line; `render()` calls the stage and then `draw_plate` exactly once each, plate last by line
number; `PLEX = 22`; the deck builds 66 polys; no `hole_quad`/`HOLE` left), plate geometry for all 23
concepts (inside the canvas, inside the reserved strip, band inside plate, jarvis's own text metrics
inside the band at that canvas height), the `anchor.json` contract in all three folders (names, 16
fraction pairs, canvas vs live `layout()`, identical md5, no stale `"hole"`), `_anchors_map()` proven
against a temp copy for both `"plate"` and the `"hole"` fallback, the readout extent vs the plate for
every concept at every yaw, 27 baked frames zlib-decoded back off the disk (indexed IHDR, palette
carries the fill, the plate interior sampled point-by-point and proven exactly `KEY`/`SLATE`, frame
and corner bracket present), all 16 laptop yaws decoded, the keyboard proven as bright pixels inside
the projected key bed on `laptop` and `cpu`, 9 routing sentences plus 3 Greek ones through
`translate_command()`, the inventory question and its non-hijack negatives, the empty-folder reply
with neither temp nor working dir holding a png, twelve `handle()` sentences proven to return the
2-tuple, and the live `config.json` md5-compared before and after: untouched. `JarvisApp.attention/
bring_back` are class-level tripwires that raise; nothing opens, shows or focuses anything.
`hud_calm_fps` is **still 12** and `hand_detect_fps` **still 12**.

### 7.42 "He is taking a really long time on tasks heavier than simple questions — it cannot even answer 7th grade maths properly" (`MK 42-8`)

**First, his numbering.** He put the record straight: *"This is not MK 50 this is MK 42-8 and now when we add
that loading screen and the ui change it will be MK 43."* The maths and the brain belong to the `MK 42`
generation as patch 8, and everything I had been stamping `MK 43`…`MK 49` was `MK 42-1`…`MK 42-7`:

| what the file said | what he calls it | what it was |
|---|---|---|
| `MK 43` | `MK 42-1` | art the size of the screen, the live numbers inside the see-through base, the panel steps aside |
| `MK 44` | `MK 42-2` | 1286×962 art and the lossless indexed PNGs (his verdict on the corner-window minimise came in the same breath) |
| `MK 45` (+ its `-1`) | `MK 42-3` | minimise as a paint layout inside the panel, the camera's real frame budget; the `-1` was the "what holograms do you have?" skill, a patch inside that same build |
| `MK 46` | `MK 42-4` | the low-poly restyle of the two reference pictures, HAND / BRAIN / VOICE, and the readout band |
| `MK 47` | `MK 42-5` | the plexus — every surface a net of light, nothing filled |
| `MK 48` | `MK 42-6` | the Iron Man stage: cone, pins, schematic panels, corner furniture |
| `MK 49` | `MK 42-7` | the deck keyboard, the readout plate under the projection, the 22 px lattice |
| *(drafts called* `MK 50`*·`51`* | **`MK 42-8`** | this section: local maths and one deadline for the brain |
| `MK 43` *(that stamp, again — for the panel this time)* | **`MK 42-9`** | §7.43: the azure panel and the loading screen |
| `MK 43-1` | **`MK 42-10`** | §7.44: the reactor becomes the video's ball of light in the hologram's blues, and the green state lamp goes |
| `MK 43-2` | **`MK 42-11`…`MK 42-13`** | §7.45: that ball of light measured off the recording — a projected net with depth, five rates instead of one, solid arcs outside the rim, then the same object settled by pixel-against-pixel measurement and given its own clocks |

Nothing after that line reused a base number: `MK 42-14` moved the generator's geometry into `jarvis.py`,
`MK 42-15` (§7.46) made the holograms live 3D and shipped the 23 `.glb` assets, `MK 42-16` (§7.47) ended the
launch freeze, and `MK 42-17` (§7.48) is the core you can choose, the bigger and dotter ball, the end of the
flashing letters and the first hologram drag that actually arrives.

The old stamps stay inside the code and in §7.34–§7.41 as the accurate timeline — a boot line saying
`MK 47` was one of those patches. Only `BUILD` and the header table moved.

**Two problems, one sentence.** A school sum went to the online brain, and the online brain was slow. Both
halves had to be fixed or the complaint would have come back.

**Arithmetic is a skill now, not a request to the internet (`math_answer`).** Before it, only six fixed
prefixes were caught and everything else fell through; worse, `%` was read as Python's *modulo*, so
"what is 15% of 80" answered **15** — a wrong number, not a refusal. The pipeline is now: fold the spoken
words (`_MATH_PHRASES`, `_MATH_DENOMS`, `_MATH_FILLER`), then **refuse the whole sentence if a single
letter is left that is not an allowed function name** (`_is_arithmetic`), then evaluate the AST with an
allow-list of operators (`safe_math` — no `eval`, and hostile input raises). What it answers offline:

| form | example | answer |
|---|---|---|
| the four operations, words or symbols | `what is 12 times 7`, `2**10`, `100 divided by 7` | 84, 1024, 14.285714 |
| word numbers and fractions | `twenty-one plus twenty-one`, `two thirds of 90`, `1/3 of 90` | 42, 60, 30 |
| percentages | `15% of 80`, `15 percent off 200`, `25% more than 40` | 12, 170, 50 |
| **a percentage of a pair** *(new here)* | `18 is what percent of 45` and its two sibling orders | **18 is 40% of 45.** |
| roots, powers, factorials, remainders | `square root of 144`, `5^3`, `7 factorial`, `17 mod 5` | 12, 125, 5040, 2 |
| **rounding to places** *(new here)* | `round 3.14159 to 2 places`, `correct 7.356 to 1 dp` | 3.14, 7.4 |
| linear equations | `solve 2x + 6 = 18`, `3x - 9 = 0` | x is 6, x is 3 |

Measured on this machine: **~0.3 ms per question** for a 20-sentence sweep, and 12 of those 20 sentences are
answered without a network at all. The two that were added while writing this section matter more than they
look. *The percent trio* — `18 is what percent of 45`, `what percent is 18 of 45`, `what percent of 45 is 18` —
is the single most common line in a 7th-grade paper; run through the generic percent rules it produced
"18 **what percent of** 45 is 40", the right number in the wrong sentence, so all three orders are matched
by name (`_MATH_PCT_PAIR_RX`) and answered as a percentage. *Rounding* had a sharper edge: Python's own
`round()` is banker's rounding on a float that cannot even hold the number, so `round(2.675, 2)` is **2.67**
and `round(2.5)` is **2** — a teacher marks both wrong. `_math_round_school()` quantizes with
`Decimal`/`ROUND_HALF_UP` (2.68, 3), which is what the syllabus says.
Greek reaches the same engine (`ποσοστό`, `τι ποσοστό`, `πόσο τοις εκατό` in the word map), and both new
reply shapes have their own Greek patterns, so "τι ποσοστό του 45 είναι το 18" answers
*18 είναι 40% του 45.* rather than half-English.

**A routing bug found on the way.** `"time" in text` matched inside **"times"**, so `what is 12 times 7`
was answered with the clock. Now `\btime\b` (whole word), the same lesson as `MK 41-1`'s `\blog\b`:
a substring keyword test will eventually collide with another feature's trigger word.

**The brain walks its models under one deadline.** A single overloaded model used to cost 25 s a shot with a
1 s sleep between attempts, the cascade walked four of them and the OpenAI shim then walked the same four
again — minutes of silence for a question a healthy model answers in three seconds. Now:

| rule | code |
|---|---|
| one budget for the whole `ask()`, shared by every model and every transport | `deadline = now + ai_deadline` (clamped 5…600) |
| one attempt per model, no sleeping, no second try | `_ask_gemini` / `_ask_gemini_native` |
| a model that just failed is skipped for two minutes | `COOLOFF_SECONDS = 120` |
| the list is cut to `ai_max_models` so a dead key cannot walk the whole catalogue | `_model_list()` |
| the model that actually answered is remembered and tried second next time | `_won()` → `ai_last_good_model` |
| a transport error gives up instantly instead of retrying four times | `kind == "http"` raises at once |
| the OpenAI shim on a Gemini key is only tried behind a *"no such model"* | `not tried_gemini or last_error_kind == "model"` |
| every hop is named in the log with its own time | `self.note`, wired by `JarvisCore._new_brain()` |

**⚙ SETTINGS** holds the one knob a user should have to touch — **"Seconds I wait for my online brain"**
(`ai_deadline`, slider 5…90, labelled *snappy … patient*) — plus a live read-out that prints
**"Last answer: \<model\> in N.Ns (M attempt(s))."** and **TEST MY BRAIN NOW**, a timed self-test that
answers on the screen — which model replied, in how long, how many hops it took — because "JARVIS is slow"
used to be unanswerable from the outside. `ai_timeout` and `ai_max_models` stay in `config.json`, where all
three live: they are in `_BRAIN_KEYS`, so **APPLY** rebuilds the brain and a new budget is live without a
restart.

| key | default | meaning |
|---|---|---|
| `ai_timeout` | `15` | seconds for one request to one model (3…300) |
| `ai_deadline` | `30` | seconds for the whole question, every model and transport together (5…600) |
| `ai_max_models` | `4` | how many models one question is allowed to walk (1…8) |
| `ai_last_good_model` | *(written by JARVIS)* | the model that replied last, tried right after `ai_model` |

Verified invisible: `_mk43_test.py` §1–§3 pins the exact answers, the 25 hostile inputs that must raise, the
25 real questions that must **not** be claimed as sums, the deadline/cascade/cool-off/remembered-winner
semantics with a fake transport, and the SETTINGS brain widgets on a real Tk root that never maps.
`hud_calm_fps` is **still 12**.

### 7.43 "Make it the same blue that you use for the holograms — and add this nice loading screen from the video" (`MK 43`)

His words, with a screenshot of the minimised reactor and a 22-second screen recording attached: *"Replace
this part of the ui with the one on the video. I want you to instead of this yellow orangish ui make it the
same blue that you use for the holograms. Also add this nice loading screen from the video."* Two jobs, and
one build number: `MK 43`.

**The panel wears the hologram's inks.** `THINKING` was `#ffb020`, and that single amber is the biggest
reason the whole panel read as "yellow orangish" — the reactor, its arcs, its ticks, the clock and the state
word all take it. The accent is now taken from the renderer's own three inks, which is what *"the same blue"*
literally means here:

| jarvis.py | hex | the hologram's name for it | used for |
|---|---|---|---|
| `AZURE` | `#68cafa` | `CORE` — a lit edge on the model | `THINKING` *(until `MK 43-1` — §7.44)*, SYSTEM log lines, timers, every self-test button, the boot frame |
| `AZURE_DEEP` | `#3496d0` | `MID` — an ordinary mesh line | dimmer rules and secondary text |
| `AZURE_BRIGHT` | `#ace6ff` | `NODE` — a vertex bead, the brightest thing on screen | `SPEAKING`, the admin badge, what must stand out |

Four colours stay warm on purpose, because recolouring a *signal* is a usability loss and not a style win:
the CPU temperature warning, the two-press close confirmation (`#ffcc44`), the red danger lamps (✕,
`MIC: OFFLINE`) and the pinch lamp the hand HUD lights while the camera sees a pinch (`PINCH_DOT #ff8a3d`,
which the self-test text tells him to watch for). `LISTENING` kept its green here — "that is a microphone
lamp, not part of the panel's identity" — and `MK 43-1` took even that away, because the panel he then
photographed was still reading green (§7.44). The suite proves the identity rather than the vibe: `AZURE`,
`AZURE_DEEP` and `AZURE_BRIGHT` are asserted equal to `CORE`, `MID` and `NODE` imported out of
`_mk43_gen_holo3d.py`.

**The loading screen is a paint mode, not a window.** That is the whole design decision, and it is forced by
his other standing instruction — *"STOP POPPING HIM UP WHILE YOU WORK… IT IS NOT EVEN CLOSING!"* Every bug of
that family came from an extra always-on-top `Toplevel` that could be raised, could hold focus and could
refuse to go away. The boot screen is therefore drawn on the panel's **own fullscreen canvas**, and the panel
never moves, never gains a second window, and never has to be closed:

| piece | what it does |
|---|---|
| `BOOT_STAGES` | `CORE, CONFIG, LIBS, VOICE, BRAIN, MEMORY, TIMERS, MIC, BROWSER, SYSTEMS` — the order `boot()` actually works in, one row per real milestone |
| `boot_stage(name, detail, state)` | lights one row and gives Tk a chance to paint it: `root.update()` is what turns during the thread-blocking work, and `boot_screen_ms` is a **floor** per stage (clamped 0…400, default 90) so ten milestones do not flash past in a tenth of a second. A slow machine pays nothing — its real work is already longer |
| `state` | `ok` / `warn` (works, not at full strength: an optional library is missing, no AI key) / `bad` (this machine cannot do it: no voice engine, no microphone) / `off` (he never asked for it). Splitting them keeps the screen honest: a friend with no Gemini key gets a blue note, not a red FAILED over something JARVIS is managing without |
| `_boot_box(w, h)` | the stage layout, sized from the canvas: bracketed frame, top tick ruler, the title on two lines, the row band, and the reactor on the right — fitted so nothing lands outside the canvas at 1280×800, 900×620, 620×420 or 340×240 |
| `_draw_boot(t)` | paints it: rows with their own mini bar, a glowing azure reactor, one long segmented progress bar and the percentage |
| `boot_begin()` / `end_boot()` | `grid_remove()` on the log column and the typed-input bar (the one hide Tk undoes exactly — a later `grid()` restores the row, column and sticky it last had), `delete("boot*")` and a `grid()` when the work is done |
| `BOOT_TIMEOUT = 45 s` | a loading screen that never ends is a wall, so it gives up and shows the panel anyway |

**Two things it deliberately is not.** Not theatre: the bar counts *stages that reported*, whatever they
reported, so a hung boot shows exactly which row never turned OK instead of freezing at 60%. And not silent:
`end_boot()` writes one SYSTEM line — `Boot screen was up 0.3 s, 10/10 stages reported (7 online, 1 limited,
1 failed).` — with the stages that never reported named, so "he was stuck on the loading screen" is a line in
his log rather than a guess.

**The way out is never hidden.** The window controls are `.place()`d over the canvas, not gridded, so the ✕
stays reachable the whole time the screen is up. And because `grid_remove()` folds the input bar away, the
old blind `focus_force()` on a timer would have grabbed a widget that is not there: focus now waits for the
screen to come down (`_focus_entry_when_ready`), which also ends the last of the start-up keyboard steals.

**⚙ SETTINGS, the three rows above "MINIMISED REACTOR"**: a tick box (**Show the boot loading screen**), the
dwell knob (**Stage dwell (ms)**, 0…300, labelled *instant … watched*), a status line that spells out what the
current settings will actually do (stages, dwell, deadline — this changes the *next* start-up, not the screen
he is looking at), and a **Preview the boot screen** button that runs the whole screen on the panel's own
canvas at 340 ms a stage (~3.4 s). The button reports instead of doing nothing:
`Previewing now: 10 stages, 340 ms each.`, a second press while one is running is refused rather than
stacked (`The boot screen is already up.`), pressing it with the box off says
`The boot screen is OFF in the settings. Tick it, press APPLY, then preview it.`, and turning the box off in
the same window takes a running preview down with it.

| key | default | meaning |
|---|---|---|
| `boot_screen` | `True` | show the loading screen while `boot()` works; `False` gives the plain panel from the first second |
| `boot_screen_ms` | `90` | milliseconds each stage is held on screen (0…400; `0` advances exactly as fast as the work) |

Neither key was in his `config.json`, so the new defaults apply with no migration — the usual trap
(a saved old value beating a new default) did not bite this time.

**Verified invisible, as always.** `_mk43_test.py` runs **164 checks, 0 failures** with no window ever mapped,
no camera opened and `APP_DIR`/`CONFIG_FILE` pointed at a temp copy. The boot screen is drawn on a **real**
`tk.Canvas` inside a withdrawn `-alpha 0.0` root whose `winfo_width/height` are pinned — the only way an
invalid Tk option shows up is Tk itself accepting the `create_*` call — plus a bbox sweep proving nothing
lands outside the canvas at four sizes, and a short-canvas pass proving the rows stay contiguous and say
`and N more stage(s)` when they cannot all fit. Two Tk facts had to be learned to get there: a synthetic
`event_generate("<Button-1>")` never reaches an **unmapped** widget, and `tk.Scale` has no `-text` option, so
a widget walk that only records `cget("text")` silently drops every slider. The fix for the first is
`fire_click()`, which calls the Tcl command tkinter registered for the binding — the real APPLY closure then
runs on a real `Event` with nothing on the screen, which is how the config write and the brain rebuild got
proven. Section 9 then reads the two `README-FIRST.txt` files back at the code: every sum the friend's README
quotes must answer locally **with the number it prints**, the five questions it promises must *not* be claimed
as sums, both headers must name `MK 43`, no retired `MK 44`…`MK 49` stamp may survive in a heading, and the
quoted SETTINGS labels plus the preview button's exact verdict string must really be in the prose — so the
bundle documentation cannot drift from the build it ships with. `hud_calm_fps` is **still 12**, `hand_detect_fps` **still 12**, and the live `config.json` md5 is
unchanged before and after.

### 7.44 "What is that?? I told you to replicate the one from the video — and make it the same blue as the holograms" (`MK 43-1`)

A screenshot of the running panel — green clock, green `◈ LISTENING ◈`, green concentric rings with
`JARVIS / CORE` in the middle — and: *"Umm the loading screen is perfect but... what is that?? I told you
to replicate the one from the video! And also make it the same blue as the one from the holograms"*. Then,
while I was still reading frames off the recording, the correction arrived in capitals: *"NONO I RED YOUR
THOUGHTS I DONT WANT TO COPY THE LOADING SCREEN! I WANT TO COPY THE YELLOW ORANGE THING FROM THE VIDEO AND
MAKE IT BLUE!"*

So two things, and the first was a stop:

- **The boot screen is frozen.** He called it perfect, so `_draw_boot()` was not edited by one line. The
  suite now pins its item count (`BOOT_PIN = 200`) and checks that `_reactor_sphere` does **not** appear
  inside it — the cheapest possible guard against me "improving" the thing he likes while he is asleep.
- **The centrepiece was the target.** The dial in the middle of the panel — three faint rings, five dashed
  arcs, 36 tick marks — is a speedometer. What the video shows from 7 s onward is a ball of light.

**What the reactor is now.** `_reactor_sphere()` paints, in six layers: the globe's own ambience and two
rings of atmosphere *behind* everything; a dust cloud outside the rim, each mote a short streak along its
own orbit and half of them drifting against the sphere; the mesh itself — lit rim, eight meridians whose
half-width is `R·cos(phase)` so the globe turns for the price of a multiply, six parallels; three thick
dashed broken orbits tilted at different angles; nine ray bursts of deliberately uneven length; and the
core, stacked solid discs falling off to white. `JARVIS` and `CORE` are painted in the slow text layer,
sized from the returned `core_r`, with a dark halo so they stay readable inside the light.

**The four states are a brightness ramp, not four colours.** The green era is over — `STATE_COLORS` is
`#3496d0` (`MID`) / `#68cafa` (`CORE`) / `#ace6ff` (`NODE`) / `#d9f3ff` (NODE one step nearer white), and
`SPHERE_ENERGY` (0.0 / 0.45 / 1.0 / 0.7) drives the spin, the ray reach and the core's breathing, so
THINKING visibly works harder than IDLE. The MIC dot beside the sphere is now the microphone lamp, which is
where that job belonged — the *state* is spelled out in the label, and the sphere behind it carries the
intensity.

| | wide panel | corner (minimised) |
|---|---|---|
| the dial it replaced | 96 canvas items / motion frame | 36 |
| the sphere | **54** | **29** |

Item count is the only lever I was allowed to pull: `hud_calm_fps` is **still 12**, and the suite now fails
if that default is ever raised again — this machine has been regressed at 15, 16 and 16. A corner reactor
draws a *coarser* sphere (one orbit instead of three, four meridians instead of eight, half the dust, five
rays) rather than an identical smaller one, because in a corner there is no room for 22 equalizer bars
either.

**No colour was invented for the panel.** `FIELD_INK #0a2c40` is the renderer's ink for what sits *behind*
a hologram; `FIELD_DIM #051620` is the next rung down of the same ladder (`FIELD_COLOURS` steps `FIELD`
down by level in `_mk43_gen_holo3d.py`), so the outer haze is a dimmer FIELD and not a new colour. A test
walks every item the real Tk canvas ends up holding and fails if any `fill` or `outline` is outside that
ink set.

**Tk lessons learned the expensive way, all of them from files rather than from his screen:**

- A tilted orbit is a `create_arc` on a **squashed** bounding box offset vertically. Tk cannot rotate an
  oval, and a wide flat ellipse sitting above the centre *is* a ring seen at an angle.
- Glow goes **behind** the mesh. The first version drew the core's dim outer step on top of the sphere and
  it erased the lines through the middle, leaving a dark donut around a bright dot.
- A bloom with no alpha is stacked solid discs, and it only reads as light if every step is brighter than
  the one outside it — hence `_ink_lit()` (0…765), and hence the `bright` step is *skipped* when the state
  colour is already brighter than it (THINKING and SPEAKING would otherwise paint a grey ring inside the
  light).
- Evenly spaced spokes are a compass rose however much you jitter them; the angles had to be a real
  scatter. Same for length: a field of equally long, equally bright streaks is a sun badge.
- Sparks start at the surface, not the centre. Nine streaks fired from the middle turned the globe into a
  hedge of lines and it stopped reading as a sphere.
- The dust/ray geometry is generated **once** from a fixed seed and cached (`_sphere_parts()`), otherwise
  re-randomising every frame is television static. `__init__` plants both caches and the test asserts the
  second call returns identical tuples.

**Verification stayed invisible** — no window on his screen, no camera, no dot. A `Recorder` canvas stub plus
a PIL replayer rendered the real `_reactor_sphere` to PNGs for me to look at, and the shipped suite paints
on its own withdrawn `tk.Tk()` root at four canvas sizes (1920×1080, 1280×800, 900×620, 620×420) and all
four `hud_tuck_corner` settings, so every `create_*` call is genuinely executed by Tk and a bad dash tuple
or option dies here instead of on his panel. 22 new checks in this section alone, including that nothing is
painted past `2.05 · base`, so the clock, the MIC dot and the equalizer keep their places. The suite
(`_mk43_test.py`, still kept in the folder) is now at **190 checks, 0 failures** — up from the 164 §7.43
shipped with.

Boots as **"MK 43 fully operational. Starting systems..."** — a change of look inside a generation does not
move the base number, and this is his `MK 43-1`; the first SYSTEM log line reads `JARVIS core initializing...
(build MK 43-1)`, which is the only way to tell the two apart. No new window, no new setting, no focus
steal: nothing about the window code was touched. `hud_calm_fps` 12, `hand_detect_fps` 12, and the live
`config.json` md5 unchanged before and after.

### 7.45 "What is this budget 1$ version???!! What you made is a still blue circle — EXACTLY COPY THE ONE FROM THE VIDEO" (`MK 43-2`)

*"WHAT IS THIS BUDGET 1$ VERSION???!! Did you not see the video???? What you made is a still blue circle!! I
want you to EXACTLY COPY THIS PART IM SHOWING YOU ON THE VIDEO AND JUST MAKE IT HOLOGRAM BLUE! PLEASE! (Not
the other stuff from the video only that orange you know the one in the center!"* — with
`20261024133205.mp4` attached (1920×1080, 25 fps, 1426 frames, 57.04 s).

He was right on both counts, and the reason was mine: §7.44 was drawn from a memory of the recording. This
time the recording was measured. `C:\Users\alexa\AppData\Local\Programs\Thonny\python.exe` has cv2 5.0.0 and
numpy where the system 3.14 does not, so it read the frames; no ffmpeg on this box.

**What the video actually says** (the object's centre ≈ (960, 545), crop `f[95:995, 465:1455]`, R ≈ 450 px):

| measured | value | what `MK 43-1` did |
|---|---|---|
| hot core | **0.11 R**, bloom to **0.33 R**, pedestal of light to ~0.85 R | solid blue filled out to **0.435 R** — a coin |
| crossings per circle at r = 120/200/300/380/430 px | 186 / 384 / 549 / 328 / 311 | a handful of rings |
| background grey over the same radii | 96 → 72 → 42 → 21 → 4 (lit from the centre, dies at the rim) | uniform |
| straight spokes from the **centre** | 18–30, reaching **1.15–1.3 R** | 9 hung off the rim, reaching 2 R |
| arcs outside the globe | 2–3 **SOLID** at 1.2–1.53 R, 12–49 px wide, tapered | 3 thin *dashed* gimbals crossing it |
| their true angular speed | **~125 deg/s** (≈3 s per revolution) | `spin = t·(0.45+0.85·energy)` ≈ **13.5 deg/s** at IDLE |

That last row is the word "still". Nine times too slow, at rest.

**What `_reactor_sphere()` paints now** — seven layers, in this order, because the order is not a style
choice: atmosphere (`FIELD_INK` filled at 0.80 R, `FIELD_DIM` ring at 1.20 R, `FIELD` ring at 1.06 R) → the
**far** half of every parallel in the two dark inks → the centre-origin spokes (a `create_line` from
`cx − r₁·cos` to `cx + r₂·cos`, white tip past 1.24 R) → the triangle strips → the bloom stack (five graded
discs, `1.60 / 1.12 / 0.75 / 0.48 / 0.30 × core_r`, `core_r = R·0.34·pulse`) → the **near** half of every
parallel plus the rim → dust, then the ribbons.

- **The net is projected, not faked.** `_sphere_mesh()` builds nine latitude rings (`−70°…+70°`, node count
  `max(5, round(20·cos lat))`, alternating rings offset by half a cell), `_sphere_frame()` orthographically
  projects them to `(x, y, depth)`, and `_depth_runs()` splits each projected path where `p[2] >= 0.0`
  changes sign so the far side can be painted in `FIELD`/`FIELD_DIM` *under* the bloom and the near side in
  the state ink *over* it. §7.44 cheated with `R·cos(phase)` half-widths, which is why it read as a printed
  circle with a front only.
- **Density is bought by multiplexing, not by item count.** One `create_line` with 40 points is 40 chord
  segments in one item (56 polylines → **439 segments**), and one `create_arc` whose `dash` is `(1, 5+n)` is
  ~30 particles in one item. Ten dashed orbital bands and ten spokes are the video's thousands of motes and
  its 18–30 spokes at 20 items' price.
- **The ribbons are solid, thick and outside.** `ws = max(0.09, R/110)` so widths stay fractions of the
  globe (the video: 0.03–0.11 R), three tilted orbits at 1.20 / 1.30 / 1.48 R, each broken into a bright
  head and dimming tail pieces, `start = phase + spin·4.20 − sweep·(k+1)/m`. `4.20·ramp` at IDLE is the
  measured ~125 deg/s.
- **Five rates, not one.** `spin·4.20` ribbons, `·2.30` dust, `·1.70` spokes, `·0.85` the mesh, and the
  `0.72 + 0.62·energy` idle floor. The difference in rates is what makes it read as alive — §7.44's single
  multiplier made the whole picture slide as one decal.

| items per motion frame | the dial (§7.43) | `MK 43-1` | `MK 43-2` | cap |
|---|---|---|---|---|
| wide panel | 96 | 54 | **82** | 96 |
| corner | 36 | 29 | **33** | 36 |

**Denser, and still under the old ceilings.** The benchmark that justified spending the difference was run
on a real withdrawn `tk.Tk()` canvas at 1280×800: **50 items = 2.09 ms/frame, 66 = 2.02, 80 = 2.37,
92 = 3.10** — item count is *not* what this paint method costs; the projection maths is, and the whole
sphere lands at ~2.4 ms. `hud_calm_fps` is **still 12** (it was raised to 15 in `r38`, to 16 in `r40` and to
16 again in `r41`, and each of the three cost him the panel — see §7.25, §7.27 and §7.28) and the suite now
fails if that default is ever raised again.

**Tk lessons, all of them learned from files rather than from his screen:**

- `canvas.bbox(arc)` is the **drawn sliver**; `canvas.coords(arc)` is the whole oval the arc sits on. The
  test measured 15–68 px against a 98 px globe until it used `coords`, which then reported the honest
  112–138 px.
- A `@staticmethod` on `JarvisUI` dies in the harness: `BootUi.__getattr__` wraps any callable in
  `MethodType`, so it injects `self` — `TypeError: takes 1 positional argument but 2 were given`. This is
  the `_ink_lit` lesson from §7.44 repeating, so `_depth_runs` is an instance method and says why.
- `width=max(1, …)` instead of `max(0.09, …)` made a corner ribbon three times the size of the globe it was
  orbiting: the nominal widths (11, 7, 4…) are pixels on a 450 px reference, not on a 60 px corner.
- The strips go **under** the bloom. Drawn over it, the middle became "a spider web laid across a lamp" —
  and the measurement says the reference's middle really is blown out (grey 96 at 0.27 R).
- Dust painted in `FIELD`/`FIELD_DIM` is invisible on this panel. It is `bright`/`color` or it is nothing.
- A rotation histogram cannot see this object turn: it is near azimuthally symmetric, so 72 angular bins
  read **0.0 deg/s**. The speed came from visual motion grids across frames instead.
- The first `root.update()` on a cold canvas costs ~0.45 s on this machine and the second 0.08 s, so the
  "a zero dwell costs nothing" check now warms Tk before it times — otherwise it measures Tk waking up and
  not the knob.

**Verification stayed invisible** — no window on his screen, no camera, no dot, no `attention()`. A
`Recorder` canvas stub plus a PIL replayer (`paint_preview.py`, deleted after the build) rendered the real
`create_*` calls to `sphere_sheet.png` (four states × three times) and `compare.png` (the video's frame
beside the panel's), and the shipped suite paints on its own withdrawn root at four canvas sizes and all
four `hud_tuck_corner` settings. `_draw_boot()` is still frozen: `BOOT_PIN = 200` items, and the section
still checks `_reactor_sphere` is not inside it. **12 new checks** (net density, triangulation, solid thick
ribbons, their radius, core size, core grading, the four rates, the idle floor, centre-origin rays, the 3D
projection and depth seam, `hud_calm_fps`) — and one §7.44 check rewritten, because "the bursts are wildly
uneven" (1.9× spread) contradicted the measured spoke band of 1.02–1.36 R. The suite (`_mk43_test.py`) is
now at **202 checks, 0 failures** — up from the 190 §7.44 shipped with.

Boots as **"MK 43 fully operational. Starting systems..."**; the first SYSTEM line reads `JARVIS core
initializing... (build MK 43-2)`. No new window, no new setting, no new key in `config.json`, no focus
steal, and nothing in the hologram code changed — this is a change of look inside his `MK 43`.

### 7.46 "Now make the holograms and stuff actual 3d assets and not just rotating pictures — and WHAT IS THIS?? MAKE IT EXACTLY LIKE THE VIDEO WITH A DARKER SHADE OF BLUE, THIS IS JUST A STILL ICON" (`MK 42-15`)

Two demands in one message, and he attached the plugin (`3D Modeling (GLB)`) to the first of them. The second
one was about the reactor, which he still called a picture somebody made in Canva.

**The plugin route was declined, not ignored.** The marketplace skill wanted to run third-party code against
his folder; the safety classifier stopped it, and I did not work around that. It also would not have solved
the complaint: a `.glb` sitting next to a Tk app still leaves the app blitting sixteen PNGs. So the geometry
went *into* `jarvis.py` (`MK 42-14` was the prerequisite — the generator's shells, inserts and pedestal
moved over verbatim, not remodelled, so what the app draws is provably the object he already approved), and
the asset files are written out of that same geometry by a stdlib glTF 2.0 writer. One source, two outputs,
and they cannot drift.

**1. The hologram is projected now.** `Holo3D` (`jarvis.py:15238`) holds 23 subjects; `mesh()` assembles each
one's vertices and strokes **once** and `H3_` projection runs every frame: one yaw, one pitch, one divide per
vertex. A Tk polyline cannot lift its pen, so `_build()` merges faces that share an edge into Euler paths and
chains ends that lie within `GAP = 0.16` model units — 65 key caps become five rows rather than 65 items. The
three ink buckets are the art's own (`NEAR_INK`, `FAR_INK` = the same three colours a rung down, because a
canvas has no alpha), and the far side of a CPU that was never drawn in `MK 42-1…42-7` is now drawn.

| measured on this box | value |
|---|---|
| subjects that frame and stroke | **23 of 23**, with the `hologram/` folder **empty** |
| canvas items a frame | 81 for `system`, worst **151** of 23 (cap 170) |
| a steady frame | **2.9 ms** (worst subject); the one frame that allocates that subject's items ~14 ms |
| the first hologram after boot | **0.082 s** cold, 0 PhotoImages decoded |
| a drag | turns to any angle (`155.70°` in the suite — not a multiple of the baked 22.5° step) and tilts, clamped `2°…78°` |
| `hud_calm_fps` | **still 12** — the fourth build running on it, and a check fails the build if it moves |

The baked tour is the fallback and not the feature: tick SETTINGS > "Draw the holograms as live 3D models"
off and the 368 PNGs return exactly as they were, and if a subject ever fails to project he switches to the
pictures by himself instead of showing a blank window. `last_verdict` and the Settings status line both name
which of the two ran ("LIVE 3D — 23 model(s) drawn from geometry"), so this is never a silent maybe.

**2. The `.glb` files are real, and they carry solids as well as wires.** `_mk4215_gen_glb.py` writes
`models3d/`: 23 files, 302 KB, **8,347 vertices and 5,373 triangles**, a twelve-byte header plus a JSON chunk
plus a BIN chunk assembled with `struct` and `json` and nothing else. Each subject appears twice in its own
file — `mode: 4` triangle fans for every closed outline, then `mode: 1` line segments for the plexus on top,
in the same three ink materials (sRGB hexes converted to linear, because that is what glTF stores).

That doubling was a correctness find, not decoration: **Blender's glTF importer and the Windows 3D Viewer
only render triangle primitives** — non-surface modes are still an open request upstream
([KhronosGroup/glTF-Blender-IO #1283](https://github.com/KhronosGroup/glTF-Blender-IO/issues/1283)) — so the
lines-only export that "parsed fine" would have imported as an **empty scene** in the two places he is most
likely to drop one. An asset you cannot open is not an asset.

**3. The reactor was measured against HIS screenshot, not against my memory of the video.** Down a radius
the reference runs ~160 grey at 0.25 R, 133 at 0.39, 82 at 0.75, 22 at 0.96. The old ball could not make that
curve because it had a wide flat disc where the light should fall off. So the middle is now built out of
**six spoke tiers** — 52 of 0.205 R, 52 of 0.34, 52 of 0.55, 40 of 0.78, 24 of 1.02 and 14 thin rays of 1.30
drawn as whole *diameters* (his frames show them passing clean through the centre and out the other side),
234 in total — because `n` spokes of reach `r` crossing a disc of radius `r` put `n/r²` of themselves inside
it: shorter, more numerous and thicker as they go in reproduces the profile with lines, and nothing round is
painted there at all. Angles are a **golden-angle progression** (137.507775°) — evenly spaced spokes are a
wheel and random clusters are bunches. Rates are **per tier** (1.90/1.60/1.45/1.30/1.10/0.85, ±4 % jitter)
over a ±5° angle jitter: giving every spoke its own rate was the previous build's mistake, because a
0.62–1.42 spread shears the golden angle into a fan with a void opposite it within a second and a half. The
haze under the ball lost a rung it was missing and gained two darker ones — `#051620`, `#0a2c40`, `#103c5c` —
and the rim takes the state colour, one pixel wide, so the ball says *thinking* without a second icon saying
it. The tiers paint **outside in**: painted the other way the long dim ones draw over the core and the ball
comes out hollow, which is the flat-disc failure reached from the opposite side.

| items per motion frame | the dial (§7.43) | `MK 43-2` | this |
|---|---|---|---|
| wide panel | 96 | 82 | **73** |
| corner | 36 | 33 | **36** |

**Tk/Python lessons from this build:**

- Timing the *first* `_draw()` measures Tk allocating every canvas item that subject owns, not the paint that
  repeats twelve times a second. The budget check now warms one frame and times the second, which is why it
  reads 2.9 ms where it once read a flaky 14.3.
- Nested writers in `build_glb()` need `nonlocal bin_body` — `+=` rebinds the name, so a bytearray in the
  enclosing scope silently became a local and died on the first index buffer.
- `materials[:len(primitives)]` was an out-of-range `material` index waiting to happen: a subject that only
  uses bucket 2 has two primitives and would point at material 2 of two. All three inks ship in every file.
- A glTF accessor offset is checked against its **bufferView's** length, not the buffer's — the first version
  of the suite's own check added the view offset in and failed all 23 perfectly good files.

**Verification stayed invisible** — withdrawn roots, alpha 0, `deiconify` stubbed out, and a check that
counts the calls and still insists **0 windows were mapped**. The suite (`_mk43_test.py`) is now at **252
checks, 0 failures** (up from 202); this build added the live renderer's framing/stroke/item-cost/clamp
battery, the baked-fallback path, the `.glb` structural read-back, the six-tier and three-rung reactor
checks, and the SETTINGS/Greek surface for `hologram_3d`. `_draw_boot()` is still frozen at `BOOT_PIN = 200`
items. `jarvis.py`'s own header records why the base generation did *not* move: he ruled that live 3D plus
the finished reactor is "not finished yet" for MK 42, so this is patch fifteen of it — the first SYSTEM line
reads `JARVIS core initializing... (build MK 42-15)` and the boot line still says **"MK 42 fully
operational. Starting systems..."**.

Sources for the primitive-mode limitation: [Blender glTF 2.0 manual](https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html), [Khronos glTF asset generator — primitive modes](https://github.khronos.org/glTF-Asset-Generator/Output/Positive/Mesh_PrimitiveMode/).

### 7.47 "jarvis at launch stays at some weird freeze state! i hear Hello I am jarvis and it doesnt write on the log. Nothing moves an inche" (`MK 42-16`)

The report is precise and, read literally, impossible: he talks, so his process is alive; he writes
nothing and moves nowhere, so his interface is dead. Both are true at once because **the voice and the
screen are different threads**, and everything the panel does — draining the queue of things to say and
to log, and repainting the canvas — rides on a *single* `root.after` callback. Stop that one callback and
you get exactly this JARVIS: greeting you from a worker thread while sitting on a half-painted frame.

**What actually stopped it.** `_draw_hud()` painted the reactor's name with

```python
self.canvas.create_text(..., outline=self.PANEL_BG, width=3)   # MK 42-15
```

Tk canvas **text** items have no `-outline` option at all (`-width` on text is the *wrap length*, not a
stroke), so that call raised `TclError: unknown option "-outline"` — once per text item, every frame,
forever. And the loop read any `TclError` as *"the window has been destroyed"*:

```python
except tk.TclError:
    return          # the after-chain ends here; nothing reschedules it
```

So the very first HUD frame killed the heartbeat and the app went blind, deaf and frozen while piper kept
talking. Three structural faults turned one bad option into a dead panel:

| fault | why it was fatal |
|---|---|
| the reschedule was the **last statement** of the function body | anything that raised before it — including the two housekeeping calls (`_stay_visible_guard()`, `reveal_taskbar()`) that sat outside the guarded block — ended the chain |
| `except tk.TclError: return` guessed at *why* the error happened | an option Tk dislikes and a destroyed window looked identical to the loop |
| `_drain_events()` guarded the whole queue, not each item | one event it could not handle threw away every message queued behind it |

**The fixes.**

- **`_halo_text()`** draws the etched name the only legal way Tk allows: four halo copies at ±1 px, then
  the ink. The bogus `width=` went with it.
- **`finally:` re-arms the loop** and `except Exception:` no longer terminates anything. `_still_alive()`
  (`canvas.winfo_exists()`) is the only exit test, so a failed pass costs one frame.
- **`_loop_failure(detail)`** keeps the last six tracebacks as notes, prints them to stderr, and posts a
  visible `SYSTEM` log line for the **first three** failures — loud, then quiet, never silent.
- **`_drain_events()` guards per item**, so a poison message costs only itself.
- **`_focus_entry_when_ready()`** waits for the entry to actually be `winfo_ismapped()` on a bounded retry
  (60 tries) instead of focusing a bar that `end_boot()` has just gridded in the same callback — and it
  cannot raise a window.

**He now reports his own pulse.** `JarvisUI._loop_t` is stamped at the end of every pass, `panel_health()`
turns it into words (`heartbeat 0.02 s ago, 0 failed pass(es), loading screen down, panel parked no`), and
SETTINGS shows it live under the boot-screen tick box. A **non-Tk watchdog thread** (`_start_watchdog()` →
`_watch_heartbeat()`, 0.5 s loop, `HEARTBEAT_STALE_S = 3.0`) reads the UI thread's real stack with
`sys._current_frames()` and, once after the greeting, writes `jarvis-launch-diag.txt` beside `jarvis.py`:
BUILD, timestamp, `panel_health()`, the recorded failures, and the exact line the screen thread was
standing in. Then it logs `My screen stopped refreshing N s ago, so I wrote what I was doing to
jarvis-launch-diag.txt. Send me that file.` — a freeze that used to need a description now ships with a
diagnosis.

**Tk/Python lessons from this build:**

- Validate a widget option by **calling it**, not by remembering it. My first whitelist rejected
  `capstyle`/`joinstyle` and accepted `cap_style`/`linespacing`; a withdrawn canvas answered in one run —
  the two real ones are `capstyle` and `joinstyle`, and `corner`, `shade`, `spread`, `joints`, `data` do
  not exist on a canvas item.
- `TclError` means *"Tk did not like this call"*, not *"the window is gone"*. Treat the two as different
  failures or every typo in a paint path becomes a crash.
- An `after` chain is a heartbeat: **re-arm in `finally`**, and gate the only exit on liveness.
- A cross-thread watchdog can read a stuck Tk thread's stack safely (`sys._current_frames` is
  interpreter-level); it never needs to call into Tk to describe it.

**Verification stayed invisible** — and this build is where the suite itself changed. Sections 1-11 tested
each method on a fake app, which is precisely how a bad option survived three builds: `_draw_hud` was
never really run. Section 12 now constructs a **real `JarvisApp`** on a `QuietTk` root that is withdrawn
and `-alpha 0` for its whole life, stubs `deiconify`, `show`, `attention`, `bring_back`, `focus_force`,
the chip, the camera, the hand and the speaker, counts every real animation pass, and then breaks the loop
on purpose (a `ValueError` paint, a `TclError` paint, a malformed queued event with a survivor behind it)
and the watchdog (healthy → no file; then `_loop_t` 30 s in the past → the file must name the BUILD, the
heartbeat age, the failure count, `The Tk thread was here` and the test's own filename). Measured launch:
**61 real passes in 2.8 s** in the suite, and **213 passes in 17.7 s** on the longer standalone probe —
**0 `TclError`s raised inside `jarvis.py`, 0 callback exceptions, the greeting
in the log, 1 `after` job still pending, 0 windows mapped.** The suite is now at **279 checks, 0 failures**
(up from 252). `hud_calm_fps` is still **12** and still
pinned by a check. His log's first line reads `JARVIS core initializing... (build MK 42-16)` and the boot
line still says **"MK 42 fully operational. Starting systems..."** — a fix inside a generation names the
generation.

### 7.48 "It looks good! But make it more detailed — hologram style, more dots and a darker shade of blue — and STOP THE FLASHING JARVIS CORE / give me all three as toggles on the setting menu / I want it to actually be bigger / and the holograms are not rotatable" (`MK 42-17`)

Four complaints in three messages, and every one of them turned out to be a different
kind of bug: a real z-order defect, a design decision that was his and not mine, a
size change that had to fit an existing budget, and a Windows compositing rule that
had silently disabled a feature since the day it shipped.

**"Stop the flashing JARVIS core" — it really was flashing.** The panel paints on two
clocks (r40): the geometry layer `dyn` about 12 times a second, the text layer `txt`
about 6. Tk canvas items have **no z-index**; stacking is pure creation order, so
`delete("dyn")` + rebuild drops every spoke, ring and glow *on top of* the letters
that were created earlier. `JARVIS` and `CORE` lived in `txt`, so they vanished under
the light and reappeared when `txt` next rebuilt — a 6 Hz strobe on exactly the two
words he was looking at. The fix is one call at the end of the motion layer:

```python
if not do_text:
    real.tag_raise("txt")     # relink the tag, do not relayout the fonts
```

Raising a tag is a linked-list relink, not a font layout, so the frames that do *not*
rebuild the text pay one Tk call instead of forty. Verified on the real panel at
launch: after a motion-only pass the first text item sits at stacking index **180**
while the last geometry item ends at **179**.

**"Give me all three as toggles" — the darkness was his choice, not my taste.** I had
picked one shade for the middle of the ball and he refused the pick, so the three
candidate inks became a setting:

| `reactor_look` | name | core disc | inner spokes |
|---|---|---|---|
| 1 | PALE BLUE | `#ace6ff` | `#ace6ff` |
| **2 (default)** | BLUE CORE | `#68cafa` | `#ace6ff` |
| 3 | WHITE HOT | `#ffffff` | `#ffffff` |

> **These three hexes are what MK 42-17 shipped and no longer what he wears.** MK
> 42-18 moved the whole panel onto the ladder measured off his reference picture
> (§7.49), which contains no `#ace6ff` and no `#68cafa`: look 1 is `SHELL_PEAK`
> `#94d8f8`, look 2 is `ACCENT_HOT` `#57a6c6`, look 3 is still `#ffffff`. The three
> names, the radios and the APPLY-only writing are unchanged.

Every ink is already in the renderer's ladder — the sphere invents no colour, the rule
the whole azure palette is under — so a look changes which rung the light sits on.
⚙ SETTINGS → **REACTOR CORE** carries three radiobuttons (both languages: `ΠΑΛΕ ΜΠΛΕ` /
`ΜΠΛΕ ΠΥΡΗΝΑΣ` / `ΛΕΥΚΟ ΦΩΣ`), and picking one calls the real painter immediately:
`_look_preview` overrides the config for the panel only. Nothing is written until
APPLY; CLOSE or DEFAULTS drops the preview, so leaving the panel without APPLY leaves
him wearing the look he had. A bad config value is not a crash: garbage → the default,
an unknown number → the hottest look.

**"I want it to actually be bigger" + "more dots", inside the same budget.** The globe
radius went from `base * 1.20` to `base * 1.34` — 160 px instead of 143 on the test
canvas, 11 % wider — and to pay for it without exceeding the canvas-item ceilings
(`hud_calm_fps` is still 12 and the suite pinned 81 wide / 36 corner items against the
96/36 limits — MK 42-18's added detail moved the wide figure to 90, still under the same
ceiling) the outside-rim fractions were rescaled by `1.20/1.34`, so no ray
reaches further in absolute pixels than it did before, and the dust swell came down
from 10 % to 5.5 %. The detail is dots: bead runs went from four to **nine**, and three
new **tilted, partial dashed orbits** were added *inside* the globe next to the core —
his "the rings next to the core?? Probably more than now". They are dashed and under
300° so they read as orbits and not as a target. `reactor_base(w, h)` is now the single
home of the size formula, because the painter, the clock/`MIC`/equalizer placement
(`2.05 × base`) and the SETTINGS status line all have to agree; a status line that
lies about size is worse than none. That line tells him the pixels:

```
look 3 WHITE HOT - the middle of the ball wears #ffffff; it is 428 px across on wide panel
```

**"The holograms are not rotatable" — they never were, on Windows.** The drag handlers
were correct since MK 42 and the `bind` calls were in place, but the hologram window is
`-transparentcolor #000000` and **Windows removes keyed pixels from the hit test**. The
picture is almost all keyed, so over the machine itself the window is not clickable and
Tk never delivered a `<ButtonPress-1>` to it. A drag on the opaque readout plate
worked, which is why it looked like a half-broken feature instead of a dead one. The
fix cannot be a Tk binding, so the hologram asks Windows directly, on the tick loop it
already has — no new timer, no canvas items:

```python
pt = _WinPoint(0, 0)
user32.GetCursorPos(ctypes.byref(pt))
down = user32.GetAsyncKeyState(0x01) & 0x8000      # restype MUST be c_short
```

`Hologram._poll_drag()` runs every frame: a press inside the middle 60 % of the art
box starts a drag, moves turn and tilt it through the same `_move_drag()` the bindings
use, release ends it — and `_polled` marks who owns the drag so the Tk path and the
poll path can never double-handle one gesture. Two details that are easy to get wrong:
`GetAsyncKeyState` must be typed `restype = c_short`, because the "is down" bit is the
high bit of a 16-bit word and the default `c_int` mangles it on 64-bit; and the window's
geometry is cached in `_place()` (`_gx`, `_gy`) because `winfo_rootx()` is another thing
Tk has not worked out when the mainloop is starved. The verdict line now names the
route, so a dead drag is never a silent "no":

```
drag Tk bindings + pointer poll, art box 1149x631 at 383,210
```

**Verification.** 314 checks, 0 failures (up from 279). New in this run: the
per-look ink ladder (three distinct pictures, `#ffffff` only in look 3, luma ordering),
the SETTINGS surface read off the real panel — three radiobutton rows in order, LOOK 3
previewed by `invoke()`, APPLY as the only writer — the size/dots/budget measurements
above, six scripted pointer scenarios (press on the machine, drag, Tk event
double-handling, release, no pointer at all, click-without-drag), and the launch
stacking assertion. Two harness lessons worth keeping: a **Radiobutton's press is
handled by its own class binding, which Tk only installs on a mapped widget**, so the
harness uses `widget.invoke()` where a button uses the binding script; and a walk that
snapshots `cget("text")` **before** a click is a snapshot of the old line — the check
has to re-read the live widget or it proves the previous frame.

`BUILD = "MK 42-17"`; `hud_calm_fps` is still **12** — nothing in this build touched the
paint rate, deliberately — and `_draw_boot()` is still exactly **200** items. The boot
line still says **"MK 42 fully operational. Starting systems..."**

### 7.49 "He is getting cut off... also i can never see the os hologram for some reason. For the love of god make the whole thing (not just the reactor) dark blue" (`MK 42-18`)

Three complaints in one message, on top of the one before it ("i didnt want you to copy
the image... revert the sphere change. I just want it to be detailed. But add the sphere
as an option in settings. Not bad."). Two of them were bugs I had been treating as
bad luck, one was a design decision I had made on his behalf twice, and the fourth was
a colour problem that had only ever been half-solved.

**"He is getting cut off" — a twelve-word apology dying mid-sentence was a number.**
His log said `JARVIS: My apologies, George, it seems I had a` and then nothing. Both
brain doors — the native `generateContent` one and the OpenAI-compatible one — sent a
hardcoded **300-token** ceiling, and every model on his list that thinks
(`gemini-3.6-flash`, `gemini-3.5-flash`, `gemini-2.5-*`) pays for that thinking out of
**the same budget**, so the reasoning ate the allowance and the sentence never got to
arrive. Three separate things had to change:

| fault | fix |
|---|---|
| a ceiling nobody could see or move | `ai_max_tokens`, default **900**, a slider in ⚙ SETTINGS → ANSWER LENGTH ("brief ⇄ wordy", 128–2000 on the panel, 128–8000 accepted in config) |
| silence when the ceiling was hit | `finishReason: MAX_TOKENS` / `finish_reason: "length"` sets `brain.last_truncated`, and SETTINGS' status line adds `It was CUT OFF at 900 tokens - lift the slider above.` |
| a thinking field the door refuses | one permitted do-over: the field is dropped, the **same model** is asked again, and the refusal is remembered in `brain.no_think` |

```python
if think and self._field_rejected(exc):      # the API objects to the field itself
    self.no_think.add(m); think = None; continue
```

`_field_rejected` reads `jarvis_detail` (already lower-cased) for an "unknown name"
objection, which is what the OpenAI-compatible door says about `thinkingConfig`. A 503
stays a 503: overload is not read as a field refusal, so the do-over is reserved for the
one fault it can actually fix. The dial itself is per-series, not one guess for
everything:

```python
{"thinkingBudget": 0}          # gemini-2.5 native
{"thinkingLevel": "low"}       # gemini-3.x native
"low" -> reasoning_effort      # the compat door, and nothing for gpt-4o-mini
```

**A second cause of the same symptom, in the voice.** Sentences are prefetched into
WAVs while he is still talking, and a prefetch that failed left `done[i]` false, so
`_speak_piper` skipped that sentence *silently* — he heard the first half of an answer
and the rest never existed. A failed prefetch is now rendered on the spot and played;
the `finally:` still removes every temp WAV, fake names included.

**"I can never see the os hologram" — the pattern never accepted the word he says.**
An `os` trigger had existed since MK 42: it was
`\b(?:windows|operating system|os version|build number|service pack)\b`. He types
`os`. `hologram_concept()` returned `""`, the sentence fell through every branch to the
online brain, and the brain answered with a clarifying question and no window — while
`os.png` and its rotation frames sat in all three hologram folders the whole time. The
fix is one bounded word plus the other names he uses for it:

```python
("os", r"\b(?:os|osx|macos|windows|linux|ubuntu|debian|operating system|"
      r"build number|service pack|win\s?1[01]|win\s?11)\b"),
```

`\b` matters: an unbounded `os` fires inside "ghost", "cost" and "purpose" and would
summon a machine for a third of the English language — the same class of fault as the
MK 41-1 "ho-LOG-ram" collision (§7.45), seen from the receiving end this time. The
answer comes off his own hardware, not the network: `hologram_facts()` composes
`f["os"] = "Windows 11 build 26200"` from `platform` and `sys.getwindowsversion()` and
`_hw_readout` renders *"You are running Windows 11 build 26200."* — so it works with the
internet down. And the OS machine stopped being a borrowed laptop: `h3_ins_os()` is a
live-3D insert of its own (a floating window, a lit title bar, four rows of content, five
taskbar marks). Being routable is only half of "can see it" — `_holo()` drops the action
when the art is not on disk — so the suite now reads the tie off the filesystem: every
concept the router can name must have its first art file present in **all three**
`hologram/` folders.

**"For the love of god make the WHOLE thing dark blue" — I had only done the ball.**
The previous build moved the reactor onto the teal ladder measured off his reference
picture and left the rest of the panel wearing the old azure family, two rungs of which
— `#ace6ff` (luma 218) and `#d9f3ff` (235) — are **brighter than the brightest pixel
that picture contains** (`rgb(148,216,248)`, and nothing in it is above luma 220). That
is why his screenshot still read as pale. Every ink an eye actually reads came down onto
the measured ladder, and the state lamps became a ramp that stops at the ceiling:

| | before | after | the rung's meaning |
|---|---|---|---|
| `IDLE` | `#3496d0` | `#165a75` | a strand in full light |
| `LISTENING` | `#68cafa` | `#4798b8` | an ordinary mesh line |
| `THINKING` | `#ace6ff` | `#57a6c6` | a lit edge |
| `SPEAKING` | `#d9f3ff` | `#94d8f8` | a vertex bead — the measured ceiling |

`CYAN` — the ink most of the panel's numbers are written in — went to `ACCENT_HOT`
`#57a6c6`, the reference's **brightest COMMON** ink (248 pixels), because "brightest
common" is what a picture's colour reads as. `AZURE_BRIGHT` is now literally that
picture's brightest pixel. Four rungs were retired outright
(`#68cafa`, `#3496d0`, `#ace6ff`, `#d9f3ff`), the hologram's live-3D inks moved with
them (`BEAD_INK == AZURE_BRIGHT`, every `NEAR`/`FAR`/`BEAD` luma ≤ the ceiling), and
`HOT = "#ffffff"` survives as **the only literal white in the file**, reachable only
through reactor look 3 because he asked for it and I am not allowed to take his choice
away twice. The two backgrounds deliberately stay near-black: `_reactor_core` paints its
outermost halo in `FIELD_DIM` (luma 21) and the only dark the reference measures is its
interior at luma 20.6 — lifting the field to it deletes the ball's atmosphere, so the
deep blue comes from the ladder the light sits on, not from the field.

**"Revert the sphere change... but add the sphere as an option."** His words in the
message before this one were a verdict on my taste, not on his picture, and the fix is
the same rule I should have applied first time: he chooses, I measure. `_reactor_core`
is the dispatcher now and nothing else:

```python
if self._reactor_style() == "shell":
    return self._reactor_shell(...)      # the edge-lit ball measured off the picture
return self._reactor_core(...)           # the MK 42-17 ball — and the DEFAULT
```

The centre-lit ball he called "it looks good" came back with exactly two changes. The
inks moved rung for rung onto the teal ladder (its light distribution went
`AZURE_DIM 168 / AZURE_DEEP 410 / AZURE 556 / AZURE_BRIGHT 657` →
`SHELL_MID 162 / ACCENT 407 / ACCENT_HOT 451 / SHELL_PEAK 612` — the middle rungs came
down, which *is* the darker blue he was pointing at, and the glow stack still gets
brighter inwards). And the detail went up: **six dashed speck rings inside the globe and
three broken hatch traces across its outer half**, both underneath the starburst so
neither dirties the bloom. Nine items, measured: the wide ball went from 81 to **90**
against the ceiling of 96 it has always had, and the corner ball is still **36** of 36
because neither new layer is painted when he is minimised. `hud_calm_fps` did not move.
⚙ SETTINGS → **REACTOR STYLE** carries the two radiobuttons in both languages (`ΠΥΡΗΝΑΣ` /
`ΚΕΛΥΦΟΣ`), each previews on the real painter the moment it is clicked, and APPLY is
still the only writer. The line under them says which ball is up in one observable fact
— `reactor SHELL - edge-lit ball, measured off the reference picture` — because a knob
whose only feedback is "applied" is a silent False wearing a label. And the SHELL option
pays for itself the same way: 95 wide, 35 corner.

**Verification.** 401 checks, 0 failures (up from 314). New in this run: the token
ceiling read off the real request bodies on both doors (`maxOutputTokens == 1200` from
config, the 900 default, `max_tokens` on the compat door), the per-series thinking dial,
the field-refusal do-over proved as *two captured requests whose second body has no
`thinkingConfig`* plus `no_think` remembering it, a 503 proven **not** to be mistaken for
a field refusal, `MAX_TOKENS` setting `last_truncated` and naming "ANSWER LENGTH" on
screen, the clamp (`10 → 128`, `999999 → 8000`, `"many" → 900`), a half-broken voice
whose three sentences all get spoken, twenty routing cases run through the real
`hologram_concept()` — ten that must summon the OS machine, ten that must not, five of
those to no hologram at all — the disk census proving every routable concept's art is in
all three `hologram/` folders, the whole-palette ceiling (no ink he reads brighter than
the reference's brightest pixel, no state lamp white) over live assignments only, the
two `reactor_style` radio rows previewed by `invoke()` with APPLY as the only writer, and
the new ANSWER LENGTH slider measured as the one and only `128→2000` Scale on the panel.
One harness lesson earned the hard way, and then *fixed* rather than just written down:
**a run that overlaps other work on this box fails its own timing checks.** The fps
budget tripped at 30 ms and the 20 s launch greeting looked dead while I was compiling
next to it; a later solo run reported `mic` at **324.9 ms** while the very next sample of
the identical paint needed **13.7 ms**, and the box had **0.75 GB free of its 7.7 GB** with
someone else's `javaw` 9000 CPU-seconds in. That is scheduler theft wearing the costume of
a performance bug, and a check that lies gets "fixed" by someone chasing a regression that
does not exist. So section 11 now takes the **best of three** frames per subject instead of
the first, reads the machine's own busy-percentage with `SystemMonitor._win_cpu()` before
and after the loop, and prints **`NOT MEASURABLE: box at 98% CPU busy - rerun on a quiet
machine`** instead of a verdict when the box is over 50% busy — with the worst frame still
on the line, so a genuinely heavier paint cannot hide behind the excuse. The load-proof
half of the guard never got weaker: the **170 canvas-item ceiling** (r33: the pointer
starves on item count, not maths) passed at 151, and it is that number, not a millisecond,
that a paint regression moves. A decisive fps pass still wants a quiet box and a solo run.

`BUILD = "MK 42-18"`; the boot line still says **"MK 42 fully operational. Starting
systems..."** because `BOOT_BASE_MK` strips the patch; `hud_calm_fps` is still **12**
(fourth build running, and the three regressions that taught me that number are in
§7.38–§7.41); `_draw_boot()` is still exactly **200** items.

### 7.50 "Make jarvis able to click on results and do various thing such as scrolling on the browsing window" (`MK 42-19`)

He could already open a page and show it to me in a little window, and the window was
live: every screenshot was the real page, repainted. What he could not do was drive it.
So the ask has one sentence in it and one decision that took most of the build.

**The decision: he reads the page, never the picture.** The tempting design is "click the
thing at the pixel I am showing you" — the preview is on screen, its coordinates are
known, multiply by the scale and press. That is wrong, and it is wrong for a structural
reason: **the preview is a screenshot of a viewport, not the viewport.** It can be
dragged, resized or parked behind his panel, and a page element's centre in the picture
has nothing to do with its centre in the page. So `PAGE_SCAN_JS` (jarvis.py:12913) runs
*inside* the page over `Runtime.evaluate` + `returnByValue` and answers with
`{title,url,vw,vh,sy,sh,items:[{t,x,y,h}]}`, where every item is a link's or button's own
`getBoundingClientRect()` centre in **CSS pixels** (`cx = Math.round(r.left + r.width/2)`)
— exactly the unit `Input.dispatchMouseEvent` wants, so no conversion exists to get
wrong. The JS is also the filter: anything narrower than 8 px or shorter than 6 px is
dropped (a spacer image is not a result), anything outside `innerWidth/innerHeight` is
dropped (he cannot click what is off-screen), empty labels are dropped, `t|cx|cy` is
deduped (a card usually has the same link nested three deep), the list sorts by
`(a.y-b.y) || (a.x-b.x)` so the numbers read down the page like a menu, and it slices to
**40** — matching `PAGE_MAX`, so the two halves cannot disagree.

```python
state["items"] = items[:self.PAGE_MAX]          # jarvis.py:13450
```

**The commands.** `what can I click` reads the numbered list into the log. `click 2`
presses the second thing; ordinals and names work too ("click the second one", "click
Sign in"). `scroll down`, `scroll up`, `page down 2`, `go to the top`, `go to the
bottom`, `go back`, `go forward`, `reload the page`. The mouse wheel over his preview
picture scrolls Chrome's real page — `WHEEL_NOTCH = 120` CSS px a notch, and the CDP call
goes on a daemon thread so a wheel never blocks Tk. `SCROLL_PAGE = 0.85`, because a
"page" that leaves the bottom of the last one in view is how a person actually reads a
results list; `_scroll_height` falls back to `SCROLL_FALLBACK_VH = 600` if the page
refuses to say how tall its viewport is.

**A list that has moved is a lie, so it is thrown away.** Every action that can change
what the page looks like — `scroll_pages`, `scroll_to`, `_run_in_page`, `_click_item` —
calls `forget_page()`. `PAGE_CACHE = 3.0` seconds is the only window in which a second
request reuses the scan, so "what can I click" twice in a row costs one page read and
"scroll down, then what can I click" costs a fresh one. That last property is what makes
the numbering safe to speak aloud: the number he says is always a number off the list he
last heard.

**Names are matched, not searched.** `click_named` normalises both sides through
`_norm_target` (lower-case, `_PAGE_STOP` strips everything that is not a letter or digit,
`_PAGE_FILLER` drops the forty-odd words he uses to *point* rather than to *name* —
"the", "click", "button", "result", "please"), then scores: exact **100**, substring
**60 + 20×ratio**, word-overlap **40×hits/words**, sorted by `(-score, index)`. When two
results share a caption he says so and names the count instead of silently picking: *"the
first of 6 with that name"*.

**Two faults the tests found before he could.** The first was a real crash in the
feature, in the sentence that would have made it his favourite: `_norm_target` built the
word list with `.split()` and then handed the **list** to `re.sub`. Every name-based click
died with `TypeError: expected string or bytes-like object, got 'list'` — a bare
`click 2` was fine, so the fault sat in exactly the path a demo would never take. The
parentheses are regrouped (jarvis.py:13517) and the check now asserts the answer *and*
that no name lookup raises. The second was mine, not the product's: `de.scrollTop`
contains the substring `scrollTo`, so a test asking "did he scroll" with `in` matched the
scan script itself and passed for the wrong reason — the checks now use
`startswith("window.scrollBy"/"window.scrollTo")`. That is the MK 41-1
"ho-LOG-ram" lesson (§7.45) arriving from the other direction: a substring test on a
language you did not design is always a coin flip.

**The router had to be placed, not just added.** Page commands live in section 10b, after
super-user, settings, toggles, log, hologram, preview, system-info, weather and math, and
before the `open_verbs` block — later and a search sentence gets stolen from the brain,
earlier and "open youtube" stops opening YouTube. Three guards keep it honest:
`_PAGE_MINE` refuses to claim a sentence the hologram or settings logic already wants; a
"refresh" next to "rate", "hz" or "herz" is **his monitor's refresh rate, not a request to
reload his screen**; and no scroll/top/bottom branch fires unless the browser is actually
live or the sentence names the page — which is why "scroll down" while nothing is open
stays with the hand-tracking and mouse, and "scroll the page down" is answered.

**Never a fake True, and never a browser summoned behind his back.** `_chrome_ready` does
not launch Chrome. It returns the control, or a reason: browser control off says *how to
switch it on* ("browser control on", or the ⚙ SETTINGS checkbox), and nothing browsed yet
says "say 'search for something' or 'open youtube' first". A page that answers with no
clickables says so and names the remedy (reload), and a page that does not answer at all
is refused with Chrome's own reason rather than a blank list. Every one of those replies —
answered, refused, off, empty — is checked to be a 2-tuple `(text, action)`, because a
bare string once crashed the caller with "too many values to unpack" (§7.48) and the
harness now refuses the shape, not just the wording.

**Where you find out.** Greek aliases ride the same translator (`τι μπορώ να πατήσω` →
"what can i click", and the accented forms are matched after `unicodedata` strips the
titloi, so the unaccented way most people type them works too). HELP names the commands in
both languages, ⚙ SETTINGS → BROWSER CONTROL grew a **"What can I click?"** button that
reads the list without you saying a word, and that block's status line now carries a
`page:` entry — `page: 5 clickable, viewport 1280x800, scrolled 40 of 6000; on Cats -
YouTube (https://…)` — which is `clickables_text()`'s own report followed by the page he
is standing on. It is the whole feature made observable: it says the browser answered, how
big its viewport is, where in the document you are, and which page that was, without
opening a console. The line sits second from the bottom because the very last one is still
`taskbar_status()` — the sentence that tells you how to get him back when Chrome covers
him.

**Verification.** 491 checks, 0 failures (up from 401), **90 of them this feature**. They
talk to a stand-in Chrome that keeps a ledger of every message, so a click is asserted as
the exact coordinates it pressed and a scroll as the exact pixels, and the scan JS is
asserted as the string that reached the page — no coordinate is ever invented by the test.
The panel is a queue, not a window, so "the whole list reached the log" is read back from
the queue. Nothing was drawn on his screen: no window mapped, no camera opened, no hand
dot, and the tripwires at the top of `_mk43_test.py` fail the run if any of that happens.
New checks that earned their place: the cache is counted in *scans*, not in time; scrolling
throws the list away and the next read costs exactly one more scan; a named click picks
the best of six identically-captioned links and admits it; "show me the log" still goes to
the log and moves no page (`not cdp.calls`); "what is my refresh rate" reloads nothing;
and with control off he names the fix *and* opens no window behind his back.

`BUILD = "MK 42-19"`; the boot line still says **"MK 42 fully operational. Starting
systems..."**, `hud_calm_fps` is still **12**, and `_draw_boot()` is still exactly **200**
items. Nothing new to install: it rides the browser control he already switched on.

### 7.51 A screenshot, no words: the page command that answered with his own build number (`MK 42-20`)

He sent a picture of the running panel and typed nothing. The log inside it was the whole
report:

```
[20:14:58] YOU: Search for "ZorinOS"
[20:14:58] SYSTEM: Browser: https://www.google.com/search?q=for%20zorinos
[20:14:58] JARVIS: Searching the web for "zorinos" in my browser. Say 'what can I click'
                   for the numbered list, 'click 2' to press one, or 'scroll down'...
[20:15:16] YOU: Click the first result from the official zorin os
[20:15:16] JARVIS: You are running Windows 11 build 26200.
```

Read it carefully, because the shape of this fault is not "the feature is broken". The
search worked — `SYSTEM` names the URL his tab really opened, and the hint at the end of
the reply is MK 42-19 speaking. What failed is the SECOND sentence: a command about a page
came back as a hardware readout nobody had asked for, and the page never moved. That
picture, next to `OS  Windows 11 build 26200 / CORES 8` painted on the panel, is the bug
report.

**Two decisions of mine had to meet for it, and both were defensible alone.** Since
MK 42-18 the bare word `os` is a hologram concept (§7.49 — that was the fix for "I can
never see the os hologram"), and `hologram_concept()` returns the **first** match in
`_HOLO_TRIGGERS`. And MK 42-19 put the page router at section **10b**, *below* the
hardware readouts in section 8, which felt polite: a question about the machine seemed
more basic than a command about a window. Put together, the word that opens his
operating-system machine sat inside the **name of the site he was pointing at** — Zorin OS
— and the readout got there first:

```
hologram_concept("click the first result from the official zorin os")  ->  "os"
```

**The order is half the fix.** A page command is the clearest intent available in this
language: it names a verb — *click*, *scroll*, "what can I click" — that only the browser
answers to, while `os` is a word that turns up inside the name of anything on the
internet. So the router moved up from 10b to a new section **7b**, immediately before
`# 8. System information`, which puts it ahead of every sensor readout, ahead of the
weather (§9) and ahead of math (§10). It stays behind the log, settings, toggles, hologram
and preview routes, and MK 42-19's two non-hijack guards are what made moving it up safe:
`_page_request()` refuses a sentence that names something of his own (`_PAGE_MINE` — "go
back to the log" is about his log) and refuses a bare verb unless his browser is actually
live or the sentence names a page, result or link. So "scroll down" said about anything
else still reaches the brain, and all seventeen of §7.50's other-feature sentences still
route exactly as they did.

**The sentence is the other half.** A hardware readout answers a question about *this*
machine, so a sentence telling him to go and look at *something else* is not asking about
it. That is now written down as a guard instead of left to luck:

```python
_LOOK_ELSEWHERE = re.compile(
    r"\b(?:search|searched|google|browse|browsing|look\s?up|find|finds|"
    r"download|install|click|clicked|tap|taps|scroll|visit|website|web\s?site|"
    r"site|page|url|result|results|video|videos|track|article)\b")
```

and the readout branch checks `and not _LOOK_ELSEWHERE.search(text)` before it answers.

**Two of my own attempts were wrong before that one, and they are worth keeping in the
file because both looked right.** First I wrote an escape hatch — if the sentence says
"this computer", "my pc" or "my machine" then it really is about the hardware. Probing
showed it was dead weight: `hologram_concept("what os is installed on this computer")`
already returns `laptop`, not `os`, so the phrase I was protecting was never at risk,
while the sentence that WAS at risk ("os" alone, or "what os is installed") carries none of
those words. Then I tried a refusal list of **substrings** — `if any(w in text for w in
("install", "download", "find ", …))` — and that one was worse than useless: "what os is
installed" contains `install`, so the question MK 42-18 bought him would have stopped
being answered. A bare `in text` on a keyword is the same fault class that has now bitten
three times — `"log" in "ho-LOG-ram"` (§7.45) and `scrollTop` containing `scrollTo`
(§7.50) — and the fix is the same each time: **match words, with `\b`.**

| the sentence | concept word | guard | what he does now |
|---|---|---|---|
| `click the first result from the official zorin os` | `os` | fires | presses the top thing on the page — `Clicked … Watch my browsing window.` |
| `search for zorin os` | `os` | fires | searches for it, clicks nothing, asks the online brain nothing |
| `what os is installed` | `os` | silent | answers *"You are running Windows 11 build 26200."* — `\binstall\b` does **not** match inside "installed" |
| `os` | `os` | silent | answers, and opens the OS hologram where that switch is on |
| `what os is installed on this computer` | `laptop` | silent | answers as it always did — never at risk |

**The second thing in the screenshot was not a bug, and checking that is part of the fix.**
The preview window's status label read `waiting for the last screenshot...`. It is honest
and transient: `_grab_frame` prints that line only while `self._grabbing` is still set —
one capture is in flight on its own worker thread, so the loop refuses to stack a second —
and `_show_frame` clears it with `_set_status("")` the moment a picture lands. It lingers
*because of* MK 42-19's own improvement: after a click or a scroll `_schedule_grab(250)`
asks for the next frame a quarter of a second later instead of the usual 1200 ms, so on a
page that is still loading you see the wait on purpose rather than a stale picture. Nothing
was changed there; it is documented in both bundles so the next reader does not spend an
hour on it.

**Verification.** **497 checks, 0 failures** (up from 491), **6 of them this**, and they
run the real sentences through the real `CommandProcessor` against the stand-in Chrome that
keeps a ledger of every message. New in this run: the page router claims a command whose
target merely *names* an OS (`_page_request(...) is not None`); that same sentence presses
the exact coordinates of the top thing on the page — `(1210, 34)` — and its reply is
checked to *not* contain "running windows"; a search for somebody else's operating system
clicks nothing **and** asks the brain nothing (both ledgers are read empty, not assumed);
"what os is installed" and the single word "os" still get the build number, so the fix is
proved not to have eaten the feature it came from; and the guard itself is checked as a
word list rather than a guess — it fires on the page sentence and stays silent on
"what os am i running". The invisible-harness tripwires were untouched: no window mapped,
no camera opened, no `attention()`, live `config.json` hash unchanged.

`BUILD = "MK 42-20"`; the boot line still says **"MK 42 fully operational. Starting
systems..."** because `BOOT_BASE_MK` strips the patch; `hud_calm_fps` is still **12**;
`_draw_boot()` is still exactly **200** items. No new knob, no new words, nothing to
install — this build is two sentences routing to the right place.

### 7.52 "Make the whole panel look like the movie" — and then *"3 times in a row… the flow of it is dookie. More importantly though fix the api"* (`MK 85`)

This is the generation he approved a **new base number** for, and it arrived in two halves. The first half is the look he
asked for: the panel rebuilt as one mission screen instead of a log with a ball floating in it. The second half is what he
reported once it was running, in four screenshots of his own log and one sentence about his voice — and both halves turned
out to be the same thing measured from different sides: **a wait you cannot see feels like a broken feature, and a hole of
silence you cannot name feels like a bad voice.** So everything in this section either puts a number on the screen or moves
a ceiling to where the measurement says the truth is.

**Stage 1 — the loading screen, on the panel's own canvas.** Ten real milestones (`CORE, CONFIG, LIBS, VOICE, BRAIN,
MEMORY, TIMERS, MIC, BROWSER, SYSTEMS`), a reactor turning behind them and a bracketed frame around the whole thing, with a
`BOOT_TIMEOUT` of 45 s so a loading screen can never become the wall it was drawn to decorate. Two knobs:
**Show the boot loading screen** (`boot_screen`) and **Stage dwell (ms)** (`boot_screen_ms`, 90), and the preview button
answers in real words — `Previewing now: 10 stages, 340 ms each.` The CONFIG stage now also says `, N value(s) upgraded`
when the file it read was carrying a number from an older build (see *config.json upgrades itself* below).

**Stage 2 — the reactor is a machine, not an icon.** `reactor_style` has **four** values now and the new one is the default:

| `reactor_style` | What it is | Where it came from |
|---|---|---|
| **`arc`** *(default)* | Six concentric segmented rings turning against each other, two radial tick rings and a 180-tooth degree ruler, a scan head with its own spoke, three expanding energy pulses, five particle bands, three light beams, a circular waveform, a ten-tooth coil and a filling progress arc | `MK 85` stage 2 — "make the whole panel look like the movie" |
| `core` | The centre-lit ball of light, measured off his recording | `MK 42-11` / `MK 42-17` |
| `shell` | The edge-lit sphere he asked me to revert, kept because he said "add the sphere as an option in settings. Not bad." | `MK 42-18` |
| `dial` | The original rotating dial, before any of it | the first builds |

Because *"EVERYTHING changes EVERYTHING"*: switching the style repaints live, APPLY is what writes it, and the two older
balls and the dial are still reachable — a look he liked is never deleted by a look he asked for afterwards. `reactor_look`
(the three darkness levels) still applies on top. The item budget did not move: `_draw_boot()` is still exactly **200**
items and `hud_calm_fps` is still **12**.

**Stage 3 — four regions, one floor.** The panel is laid out as four named places instead of four independent guesses, and
each one answers a question he has actually asked:

* **LEFT — telemetry.** CPU, RAM, storage, battery, temperatures and link latency, each with its own history graph drawn
off the monitor samples rather than a decoration. The column is the 200 px envelope the bottom deck's left plate shares,
so nothing overlaps.
* **TOP — identification and connection.** Who he is, what he is listening to, whether the brain and the microphone are
up. This is where a key that was never read becomes visible instead of silent.
* **BOTTOM — the voice scope and the command deck.** Three plates on one floor: the microphone (its lamp, a measured level
gauge drawn **against the interrupt gate**, and what the feed actually is), the scope's frame with its printed ceiling and
the command echo (what you are typing, or the last thing heard), and the operation strip (state, how long you have waited
for this answer, how many frames the panel is really painting, and what the interrupter last did).
* **RIGHT — transcript and operations.** The log, the state lamp with the clock on it, and the pipeline column below.

The trace is normalised against `max(peak, gate)` and prints its own ceiling, because a silent room plotted against 32768
is a flat line that says *the room is quiet*, not *the panel is dead* — and when there is nothing to plot he draws a line on
the frame's floor and writes the reason beside it (`NO FEED ▸ the microphone is muted (MIC lamp is OFF)`,
`NO FEED ▸ the windows recognizer returns text, not samples`, and so on) instead of leaving a blank.

**Stage 4 — the waveform is his own voice, and the text layer stopped paying rent.** Two separate measurements:

* While he talks, the deck plots the loudness windows read off the WAV files Piper has *already rendered* for this very
answer — the caption reads `MY VOICE ▸ PIPER · 41 W`, and the moment he stops the microphone takes over and names which of
its reasons it is. Before this, the only trace during an answer was his voice coming back through the mic, which is a
different, much smaller signal, so he looked like he was talking to himself.
* Stage 4a measured the text layer instead of guessing at it: a frame that rebuilds its rows costs **6.7–7.0×** what a
frame allowed to remember costs, and **94 %** of its rows had not changed. The text rows are reused now (`_HudText`), which
is where the frame budget for everything above came from.

**The speech pipeline is on the screen** (`_stt_mark` / `speech_trace()`). The RIGHT column reads top-down as
*heard → recognising → answered*, and the MIC row carries the leg, the engine, the tally and the cost:
`HEARD 4 WORD(S) · 350 MS · engine cloud · 3 utterance(s) since boot · last request 350 ms`. A failure is the leg, so it
prints the reason once (`NO ANSWER · HTTP 503 · engine cloud`) and stays visible after the microphone has moved on, because
the two complaints that used to be indistinguishable — *"he heard me and ignored it"* and *"he never heard me at all"* — are
now two different rows.

**Barge-in — "if i speak while he is speaking he stops talking."** `barge_in` is **on** by default, and the reason it needs
two passes is physics: a microphone next to a loudspeaker hears *him* talking. Pass one measures his own voice coming back
through the mic while he speaks and sets the gate; a rise over that level by `barge_gain` (**1.7**) held for 260 ms raises a
suspicion. Pass two stops his audio for about a third of a second and reads the microphone with **nothing playing** — still
voiced means it was you and he stops and listens; gone means it was his own voice, so the sentence resumes from the top of
the clip it interrupted. There is a **Test: speak over me** button in ⚙ SETTINGS that says which pass it reached, and it
refuses to run silently: if barge-in is off, or the microphone is muted, or the engine has no interruptable playback, the
button names which. The tallies are on the bottom deck (`BARGE on · 4 PROBE(S) · 1 STOP(S)`).

*(That is this build's design brief, and two of its sentences are now history rather than behaviour: pass two did stop his
audio mid-clip, and the clip came back **from the top**, which is exactly what "it just makes him repeat what he said" was,
and the 260 ms suspicion was judged as an unbroken streak, which no person talking normally can hold. **§7.53 (`MK 85-1`)**
replaced both — the listening moved into the gap between sentences and the evidence became a duty cycle. Everything below
describes MK 85 as it shipped.)*

**The API, which was his priority.** Four screenshots in a row said
`JARVIS: gemini-3.6-flash did not answer (timeout, 15.1s)`, `gemini-flash-latest did not answer (overload, 2.6s)`,
`gemini-3.5-flash did not answer (timeout, 15.2s)` — and then the canned apology. None of it was the models and none of it
was his key:

1. **`ai_timeout 15` sat under the truth.** The models that answer him do it in **0.6–2.4 s**, and the ones that fail do not
fail fast — they **hang**. Fifteen seconds of hanging per hop is not a timeout, it is a budget burning.
2. **`ai_deadline 30` funded exactly two hops**, so the walk spent everything before reaching a model that could answer. The
rule this build fixes in a test is *the budget must fund at least three hops*: one hang is an event, not an answer.
3. **Both heads of his cascade were 503-and-hang magnets.** `gemini-flash-latest` returned 503 in 1.07 s or hung for 45 s;
`gemini-flash-lite-latest` took **14–20 s**. The fastest name that actually answers, `gemini-3-flash-preview`
(**1.0–2.1 s on every single call**), was not in the list at all.
4. **The thinking dial was `low`, not `minimal`.** Same question, same model: `minimal` **0.81 s / 0 thinking tokens**,
`low` **2.68 s / 260**, no dial at all **2.05 s / 258**. Hidden reasoning is billed to his wait.

So: `ai_timeout` **12**, `ai_deadline` **40**, `ai_max_models` **4**, `GEMINI_CHAT_MODELS` =
`gemini-3-flash-preview, 3.1-flash-lite, 3.5-flash, 3.6-flash`, the dial is **`minimal`** everywhere it is accepted, and a
model that refuses the field (3.7 / 3.8 / flash-latest answer HTTP 400 *Thinking level MINIMAL is not supported*) is asked
once more without it — the do-over that already existed, still one per model, never per question. A fifth bug of the same
family turned up while testing: when a config never named a brain model at all, the cascade **borrowed the
speech-to-text model name** — the 14–20 s alias — because one key drives both doors. Chat has its own table now, and its
head is the measured-fast name. **Verified live against his key after the change: 2.10 s, 1.23 s, 1.05 s, all on one hop,
all whole.**

**config.json upgrades itself, out loud.** `load_config()` does `cfg.update(user_cfg)`, which means *a saved value always
beats a new default* — right for a preference he chose, wrong for a number this file once shipped **as** its own default.
His `ai_timeout: 15` outlived the models it was chosen against, and that is how answers got cut at 15 s on a build that
supposedly raised the ceiling. So the superseded pairs are written down twice, and both are explicit:

| Table | What it moves | Example |
|---|---|---|
| `STALE_DEFAULTS` | a number that shipped as a default and has since been measured | `ai_timeout 15 -> 12`, `ai_deadline 30 -> 40`, `piper_sentence_silence 0.35 -> 0.24` |
| `STALE_BRAIN_MODELS` | a model name that used to answer and no longer does | `gemini-flash-latest -> gemini-3-flash-preview`, `gemini-flash-lite-latest -> gemini-3-flash-preview` |

It fires on the **exact old value only**, and only when **the file itself** carries the key: a fresh config has no such key
and is left alone, a ceiling you moved yourself in SETTINGS is a preference and stays exactly where you put it, and a typo
that is neither is untouched too. Anything that moves is written back once, announced by name in the boot log
(`config.json carried an old default, so I updated it: ai_timeout 15s -> 12s (this shipped as one of my defaults, and the
thing it was chosen against has been measured since)`) and counted on the CONFIG boot stage. A setting that changed by
itself looks like a bug, so it says so.

**The voice, which he called "dookie" — and he was right about the cause being different from the one he guessed.** The
timbre is not the problem: his Piper voice runs at **3.8 words per second**, a normal pace. The problem was the *shape*, and
it was measured, not listened to:

* **Every `piper.exe` call pays ~1.2 s reloading its ONNX model.** Since `MK 42-18` one call was made **per sentence**, so a
six-sentence answer paid six reloads. Worse, the loop renders the *next* sentence on a background thread while the current
one plays — and when the sentence being heard is shorter than the render taking cover for it, playback **stops and waits for
the file**. A short opener (*"Good evening, sir."*) is exactly the case that guarantees it.
* **`--sentence_silence 0.35` leaves a 0.48 s tail on every clip**, read off the WAV headers: for a six-sentence answer,
nearly three seconds of dead air, half of it after he had already said everything.

The fix is to stop treating a sentence as the unit of work. An answer is now cut into **chunks** — up to
`PIPER_CHUNK_SENTENCES` (**3**) sentences and `PIPER_CHUNK_WORDS` (**42**) words — with one exception that is the whole
point: **the first chunk stays a single sentence** so he is not silent for four seconds before saying anything, *unless*
that sentence is shorter than `PIPER_FIRST_JOIN_WORDS` (**7**) words, in which case it rides with the second and buys 0.36 s
of patience to save a second of silence. The `voice_speed` slider (**−5…+5**) finally reaches this backend at all, converted
to `--length_scale` inside the measured band (**0.90–1.10**; below 0.90 it stopped getting quicker, above 1.10 it started to
drawl). And `piper_sentence_silence` came down to **0.24** — piper's own default is 0.2.

The same six-sentence, 20.1-second answer, measured on his voice before and after:

| How the answer is rendered | piper calls | CPU | First sound | Dead-air holes |
|---|---|---|---|---|
| one call per sentence *(what shipped)* | 6 | 9.2 s | 1.48 s | **1 (+0.47 s)** |
| pairs | 3 | 5.8 s | 1.84 s | 0 |
| **threes — what ships** | **2–3** | **4.9 s** | **1.23–2.25 s** | **0** |
| the whole answer in one call | 1 | 4.6 s | **4.62 s** | 0 |

The last row is why chunking exists at all: one call is the cheapest and the slowest thing he can do, because you hear
nothing until the entire paragraph has been rendered. Re-measured after the change on a real 56-word answer:
**3 renders, first sound 1.23 s, tightest margin 3.50 s of slack** — every render finishes inside the audio that comes
before it. The sentence gaps in his own clips went from **0.47–0.51 s to 0.35–0.41 s** and the tail from **0.47 s to
0.37 s**.

**And a stall is now a number on the screen, not a feeling.** `_speak_piper` times the join on its own prefetch thread: if
the render of the next chunk is still running when the current clip stops, that wait is the dead-air hole, and it is counted
(`speech_waits`, `speech_wait_seconds`) while `speech_chunks` says how many renders the answer was cut into. The bottom
deck's `OUT` line shows it: `OUT piper · SPEAKING · 2 RENDER(S) · 0 WAIT(S)`. That line is what turns
*"the flow of it is dookie"* into either *"0 waits, so it is the pauses"* or *"4 waits, so the renders are not keeping up"*
— the two complaints have different fixes, and before this build there was no way to tell which one you had.

**Deliberately not done:** streaming Piper's raw PCM straight to `waveOut` with `--output_raw`, which would remove the last
reload from the middle of an answer. It was measured and rejected: the barge-in mechanism pauses and resumes playback by
purging the device, and a rewrite of the one part of the pipeline that has to be interruptible is a bigger risk than the
0.3 s it would save. `MK 42-18`'s rule still holds inside the new loop — **a chunk whose prefetched render failed is
re-rendered on the spot, never dropped silently**, because half a second of latency is cheaper than a missing sentence.

**Verification.** **811 checks, 0 failures** on the full ship gate, and the new ones run the real code rather than a summary
of it. On the brain side: no model that hung at the ceiling is left in the fallback list; the ceilings sit **above** the
measured answer time (12 / 40); the budget provably funds at least three hops; the dial sent is
`{"thinkingLevel": "minimal"}` on a 3-series name and `reasoning_effort: minimal` on the compat door. On the migration side,
`load_config()` is run against a scratch `config.json` in a temp directory (never his file): a stale file produces
**five** named notes and the values are checked *on disk afterwards*, not just in the merged dict, while a file carrying
`ai_timeout: 25` and `piper_sentence_silence: 0.5` produces **zero** notes and nothing is rewritten. On the voice side, the
real `_speak_piper` loop is driven by a fake synth that fails one chunk on purpose and by another that *stalls* one chunk on
purpose: the answer must be played as `wav-0, wav-1, wav-2` (the retry is offered to a later chunk only, because the first
one already has a whole-answer fallback), the five sentences must become **3 renders not 5**, `speech_waits` must be 0 when
nothing stalled and **exactly 1** when a render was made slow, the grouping must never lose a word, and one captured
`subprocess.run` proves the flags actually reach piper's command line — `--sentence_silence 0.24 --length_scale 1.0` on a
**chunk**, not a sentence. The invisible-harness tripwires were untouched again: no window mapped, no camera opened, no
`attention()`, and his live `config.json` hash unchanged by the suite.

`BUILD = "MK 85"`; the boot line prints **"MK 85 fully operational. Starting systems..."** because `BOOT_BASE_MK` strips a
`-N` patch suffix and this is a base; `hud_calm_fps` is still **12**; `_draw_boot()` is still exactly **200** items.

### 7.53 "Talking over doesnt work it just makes him repeat what he said" (`MK 85-1`)

That sentence is two complaints and they had two different causes, which is why MK 85's
self-test could honestly report "I listened and decided that was my own voice" while he sat
there saying the same line twice. Neither cause was the loudness maths.

**"…it just makes him repeat what he said" — the arbiter, not the detector.** To decide who
was loud, MK 85 had to make the room quiet, so it purged `winsound` mid-word, measured, and —
if the measurement said *that was my own speaker* — needed the sentence back. `winsound` keeps
no playback position, so there was nothing to resume: the only clip it could hand the player
again was the whole one. `_play_sentence` therefore looped while the watcher held the floor, and
every listen cost a sentence said twice on a machine whose microphone is next to the loudspeaker,
which is to say **every** listen. MK 85-1 moved the listening to where being quiet is free: the
gap **between** sentences. `VoiceOutput._listen_gap()` sits in `_speak_piper`'s loop *after* a
chunk has been said to its end and *after* the next one has been rendered, so the room would be
silent there whether or not anybody was measuring it. Nothing is purged to find out who was loud;
`interrupt()` is the only thing that stops a clip now, and a purge means the answer is his.
`hold()`, `resume()`, `clip_remaining()` and `_wait_out_of_hold()` are deleted, not dormant — a
check proves the names are gone.

**"Talking over doesnt work" — the ladder, not the gate.** The order of the two decisions was
wrong. "Be suspicious, ask for a listen" was judged on a tail of `BARGE_RUN_S` (5 windows), while
"that is clearly you, stop" demanded an unbroken 16-window tail *and* a streak of windows over the
gate with **not one soft window in it**, because `barge_is_speech` still carried MK 85's
coefficient-of-variation floor of 0.22 and the watch pass wanted a continuous run. So every rise
big enough to interrupt was also big enough to be grabbed by the ask first, and the direct-cut path
could not be reached at all: a person shouting "JARVIS, stop" bought a breath, then a
re-sent sentence. Now the evidence is a **duty cycle** — what *share* of the last
`BARGE_SUSTAIN_S` sat above his own live echo — and certainty is judged **before** an ask, with two
shapes: a speech-shaped rise held `BARGE_SUSTAIN_CUT_S` (0.40 s) whose mean is more than
`BARGE_SUSTAIN_OVER` (900) above the gate, or one held the whole `BARGE_SUSTAIN_S` (0.80 s). An ask
is refused when the tail *already has the certain shape*, so a rise is left alone to grow into it
instead of being parked. The variation floor came down to **0.16**, because a voice over a
loudspeaker is still partly that loudspeaker: it measures a real person at cv ≈ 0.17 and a fan at
cv 0.00.

**Two more causes the same measurement found.** The probe strip used to be trimmed against the
**wall clock**; on his saturated box a 0.2 s buffer arrives late every single time, so a frame of
his own echo landed inside the window that was supposed to hold silence, and the echo — loud, then
gone — is modulated enough to read as a person. He cut himself off over the sound of his own
voice. The strip is now trimmed on the microphone's own **audio clock**
(`probe_audio - len(strip) * dt >= BARGE_PROBE_SETTLE_S`), which is what the settle window was
always meant to be. And the tail used to stop being judged the moment the watcher asked for a
listen: a backend that streams one block of audio (edge-tts) has no sentence boundary, so
`_listen_gap` never opens, and the watcher sat out the whole 3 s blind while a person shouted over
him. The tail is folded and judged in that wait too, which is why the verdict distinguishes
`cut him off … without a listen` from `asked for a breath and the answer never reached a gap`.

**One more, found by the suite rather than by him.** A listen request that nobody answers was left
set after its own deadline expired — so a watcher that died mid-probe parked **every later
boundary of that answer** for 3 s each. Measured on the real `_speak_piper` loop with a request set
and no watcher to answer it: three chunks, three boundaries, **nine seconds of dead air** in a
sentence and a half. `_listen_gap` now retires the request when the breath expires, so only that
first 3 s gap is paid and the rest of the answer flows — the same three boundaries, measured again
after the fix, come out at **3.01 s total** with the request cleared and the gap shut. A rise that
still matters asks again, and an ask costs nothing.

**What he can see.** `Barge-in status` has five different answers — `off (barge_in is False)`, `on,
but the microphone is switched off`, `on, but not armed: only the cloud microphone is free while I
talk (you are on no backend)`, `on, but Windows reports no microphone to watch`, and the armed line
naming the microphone, the gate it measured, the listens and the cut-offs. **Test: speak over me**
refuses in four different ways and, when it runs, answers from the counters the live watcher keeps
rather than a script: `it worked - I stopped talking after 0.8s`, `I took a breath between
sentences, listened, and decided that was my own voice - so nothing was spoken over me, and no word
was repeated`, or `I never stopped to listen… You reached 2400 in the microphone against a gate of
1650… A barge_gain of 2.00 would have believed you.` That last number is `0.8 * peak` inverted
through the gate formula and clamped to the slider's own 1.1–4.0.

**Verification.** Section 14 was rewritten whole against this protocol — **98 checks, 0 failures**
on its own, and the whole suite is green at **840 checks, 0 failures** — and it feeds the real `_barge_pass` a synthetic `waveIn` running at the driver's own
0.2 s cadence. It makes the loudness come out of PCM instead of asserting a number, so a gate of
`900 * 1.7 + 120 = 1650` is measured rather than claimed, and the shout's margin reads 1150 over
the echo. The cases: **A** a held shout cuts him at **0.8 s with no listen asked at all** (the check
that MK 85 failed); **A2** a rise that only sometimes clears the echo asks, and the voice inside the
gap is what stops him; **B/B2** his own echo, both on a machine that keeps up and on one that
delivers every frame late, goes on without purging anything; **C/C2** a loud flat fan is asked about
but never believed, and a fan under his echo is not even a suspicion; **D/E** an answer that ends by
itself and a capture that owns the microphone; **F** the gain knob moves the gate to 2820 and the
same rise then buys nothing; **G** a backend with no gaps still cuts on a shout and still closes the
door on the way out; **H** three listens maximum, and no ask is ever left standing. Then the engine's
own side: one clip handed to the player exactly once, `_listen_gap` parking and releasing on the
watcher's word, a cut-in that does not cascade into the other four backends, the sentence loop
standing in the gap *between* clips, no `while True` left anywhere in the playback path, and the
decision ladder read back in source order — `if certain(` **before** `tts.ask_listen()`.

**One more, and it was the suite's own bug.** The run straight after the bundle rebuild failed
exactly one check: `a frame paints inside the 12 fps budget … worst 23.3 ms cpu / 26.1 ms wall …
box 81% busy; cycles measured`. Not the holograms. Every other millisecond ceiling in this harness —
the reactor at §7.44, the boot frame, the text layer — refuses to blame the code while the box is
over 50% busy, because *an item ceiling is load-proof and a millisecond one is not*. This one check
had dropped that guard on the argument that `QueryThreadCycleTime` counts only this thread's cycles,
so a metered frame can only be dearer because the geometry grew. That holds while the machine has
memory to paint in, and this one has 8 GB: with a gigabyte free, every canvas item a frame allocates
is paged back in and **that kernel time is charged to this thread**, so the meter does not exclude it.
The shape gave it away — 12.2 / 12.3 / 20.1 / 23.3 ms across nearly every subject at once is a memory
tax, while a real regression is one expensive subject. The guard is back (`loaded > 50.0` defers, and
the note now prints the RAM as well as the busy percentage), and the same code re-measured on the
same box at 32% busy came out at **5.5 ms cpu / 5.6 ms wall with 0 of 23 subjects over the 12 ms
ceiling** — asserted on merit, not deferred. The load-proof half of the pair never moved: 151 items
against the 170 ceiling in both runs.

### 7.54 *"Wtf"* — a screenshot of a Greek paragraph, and a mute he could not cut off (`MK 85-2`)

The report was one word and one picture: JARVIS had been asked, in English, to search for a Greek
title, and the answer that came out of him was a **Greek paragraph, spoken** — and when he was told
off for it, the reply he gave was `Listening is switched off, so nothing is turned into words`,
which is his microphone status, which nobody had asked about. So this patch is two defects that read
as one, a third he had been living with since MK 85, and the feature his answer to all of it asked
for: *"Also give him a real Greek voice"*.

**Defect 1 — quoted matter had a vote it should not have.** `detect_language` counted Greek letters
in the **whole** string, and one Greek letter was enough to switch. But a search title, a filename or
a line of somebody else's text is what the user is asking **about**, not who is talking. Now the
language test reads the sentence's **carrier** — `language_carrier()` strips `_QUOTED_SPANS` (`"…"`,
`“…”`, `«…»`) before anything is counted, and what is left decides it on letters, Greek against
Latin, majority rule. Single quotes are deliberately **not** stripped: Greek school forms write
`Α' Γυμνασίου`, and an apostrophe with no partner on the other side would swallow half a real
sentence. `PIPER_GREEK_HINTS` / `is_greek_voice_name()` got the same treatment — a voice FILENAME is
data too.

**Defect 2 — a hardware readout answered an order.** `\bvoice\b` is the microphone readout's trigger
word, and *"do not speak greek your **voice** is not programmed to do that"* contains it, so the
readout branch ran and printed the mic status. `_READOUT_ORDER_RX` now stands in front of every
readout: whole-word `do not / don't / never / stop / quit / cease / enough / no need / cut it out`
means the sentence is addressed **to JARVIS**, not **about his machine**, and the readout keeps out of
it. This is the fourth entry in this file's substring family after ho-LOG-ram, `scrollTop` and `\bos\b`
— and, like them, it is whole-word on purpose, because `never` sits inside a place name and `not`
inside `note`.

**Defect 3 — with `MIC: MUTED` there was no way to stop him at all.** Not "awkward": none. The barge
watcher was the **only** thing in the program that ever called `tts.interrupt()`, and it stands down
whenever `voice_input.enabled` is False, because a muted panel cannot hear him. So *"NONONONO do not
speak"* was a man shouting at a machine that had deliberately gone deaf. Now `Ctrl+Shift+Q` cuts the
sentence on **every** engine, muted or not, and the VOICE button does the same to the sentence already
in the air when it goes silent (silent mode on its own only affects replies that have not started).
`stop_speech()` logs the **mechanism** it used — `Stopped - Ctrl+Shift+Q: winsound purged, 2 speech
process(es) killed, sapi queue stopped` — because claiming a silence nobody verified is how MK 85
managed to report success while repeating a sentence. `interrupt()` stays the only stopper; the key
does not add a second path, it adds a second *trigger* to the one that works. Escape is still **not**
the key: §7.29's lesson is that a keystroke which closes a fullscreen focus-holding panel instead of
silencing him is a worse bug than the one it fixed.

**The feature — a second Piper voice, chosen by the answer's own letters.** `el_GR-rapunzelina-medium.onnx`
(62,950,044 bytes, 22.05 kHz, official `el_GR` medium voice) now lives beside the English one. The
speak path already knew the answer's language, so it only had to use it: `_piper_model_for(greek)`
picks the voice **per answer**, and one answer gets **one** voice across all its chunks, so mid-
paragraph he never changes mouth. `piper_model_greek` can pin a file by name; left empty — the default,
including in the bundle — `_find_greek_voice()` auto-detects any `el_GR`/`el-gr` voice in the folder,
so a friend who never opens SETTINGS gets the right voice for the right alphabet. The English voice is
untouched, and so is any answer that is not Greek: no second file installed means no second model
argument at all.

**Measured, on his own box, with his own `piper.exe`.** The eleven Greek words of the self-test line
rendered through the two voices:

| voice | render | audio | file |
|---|---|---|---|
| `el_GR-rapunzelina-medium` | 2.93 s cold, **1.01 s** warm (×2) | **3.86 s** | ~166 KB |
| `en_GB-northern_english_male` (the old single-voice path) | 2.31 / 2.26 / 2.39 s | **15.77 s** | ~679 KB |

That second row is what he heard: the English phoneme table reading Greek letters produces **four
times** the audio for the same eleven words, and none of it is Greek. The voice choice is not
polish, it is the difference between a sentence and a stall.

**What he can see.** SETTINGS offers **only what this folder actually holds** — the Greek menu is
built from `greek_voice_names()` on disk, so an English-only folder gets no dead menu entry, and APPLY
maps the choice back onto `piper_model_greek`. The status line names the file it loaded with its size,
and when it cannot: *"no Greek voice in <folder>"*, *"the Greek voice SETTINGS names ('el_GR-nope.onnx')
is not in <folder>"*, or *"Piper is not the engine (edge-tts), so no ONNX voice serves Greek"*. **Test
Greek voice** really loads the Greek `.onnx`, renders the eleven words, reports the render seconds and
the audio seconds it measured, plays the clip once and cleans the temp WAV up behind itself — and with
Piper not running it says so instead of claiming a silence. The deck's BARGE lamp now has five states
(`off / mute / local / no mic / on`) so the panel cannot promise a barge-in nobody armed, and the
muted line says what to press instead. HELP names the key in English and in Greek.

**Verification — 918 checks, 0 failures.** Three new sections (12 + 36 + 14 = 62 checks) plus the
existing ones extended. The language section proves a Greek title inside an English request stays
English, a Greek request that names one English product stays Greek, and that `Α' Γυμνασίου` survives
the stripping. The voice section proves the Greek answer is rendered with `-m` pointing at the **Greek**
onnx while the English one still gets the primary voice, that one Greek answer hands **one** voice to
all three renders, that `wav_seconds` reads a real header (8000 frames at 8 kHz = 1.000 s) and reports
zero rather than crashing on a file that is not a WAV, and every refusal above. The stop section proves
the key is bound on the **live** root in both spellings Tk accepts and that what the binding runs cuts
the sentence with the microphone muted. Four things the harness itself got wrong and had to be fixed:
a **withdrawn** root discards synthetic `KeyPress` events, so the binding (`root.bind(seq)` non-empty)
and the behaviour (call `_on_stop_key()` and read `interrupt_note`) are now proven **separately** —
firing the key at an invisible test panel could otherwise only ever report a false failure, and it is
the same trap that forced the named `_on_stop_key` method instead of a lambda; `_panel_lines` is a
`deque` of `(stamp, who, message)` tuples, not a list, so the log assertion slices it wrongly;
`_VOICE_KEYS` lives on `JarvisApp`, not `JarvisUI`; and the section-14 `_bg_piper(text)` fixture had to
grow the `model` argument the new call site passes, which is how the "one voice per answer" check got
written at all.

`BUILD = "MK 85-2"`; the boot line still prints **"MK 85 fully operational. Starting systems..."**
because `BOOT_BASE_MK` strips the `-N` patch suffix, so tell him which build he holds by the first
SYSTEM line (`(build MK 85-2)`) and not by the boot line; `hud_calm_fps` is still **12**.

### 7.55 *"Now prepeare for a big one… make jarvis an exe file and also make a jarvis.deb file so that he can be installed on linux"* (`MK_85_FINAL`)

Two file names, one code base, and a rule that decides everything below: **a feature this machine
does not have says why.** No silent `False`, no voice it does not own, no click it did not send.

**The three folders.** Until now one path answered every file: `APP_DIR`, the folder `jarvis.py`
sits in. That is a promise two of the three shapes cannot keep. A PyInstaller **one-file** build
unpacks its art into `sys._MEIPASS` — a temp folder **deleted when the process exits**, so anything
written there is gone before the next start — and a `.deb` installs into `/usr/share/jarvis`, which
belongs to root and takes no writes from the person using it. So there are three now
(jarvis.py:118-142): `APP_DIR` (where the running file is), `RES_DIR` (what travels *inside* the
program — `hologram/`, `models3d/`, `piper/` and its voices, `hand_landmarker.task`, the shipped
`config.json`) and `DATA_DIR` (what he writes back — `config.json`, memory, timers, the admin file,
the Chrome profile, `jarvis-launch-diag.txt`). `data_dir()` returns `APP_DIR` for a script run **only
while it takes writes**, which `_dir_takes_writes()` proves by creating `.jarvis-write-probe` and
deleting it — permission bits are not evidence, a read-only stick is — and otherwise returns
`_user_data_dir()`: `$XDG_DATA_HOME/JARVIS` or `~/.local/share/JARVIS` on Linux,
`%LOCALAPPDATA%\JARVIS` on Windows. `paths_report()` prints the four lines the boot log shows
(`started as / program / art/assets / settings`) plus `(I cannot write in my own folder, so my
settings live here instead)` when the third and fourth disagree.
**Seeding** (`_seed_config()`) is de-gated from `IS_FROZEN`: whenever the `config.json` inside
`res_dir()` is *not* the file he is about to write, that shipped copy wins over the code defaults —
it is the one carrying the API key and the `piper` folder — with everything the code has since
learned merged on top, and a plain script run reading its own folder is still not seeded at all. It
returns a **copy**, so one start cannot rewrite `DEFAULT_CONFIG` for the next.

**`JARVIS-MK_85.exe`** (`make_exe.py`, PyInstaller 6.x onefile). `--add-data` carries the 368
pictures, the 23 `.glb` assets, both `.onnx` voices with `espeak-ng-data`, the hand model and
`config.json` (API key inside, the same decision the stick makes), so one 196.3 MB file is the whole
program and the folder next to it only ever holds what he writes. Measured with `--probe`, five
starts: **13.8 s unpack + 0.8 s this file**, **15.0 s + 1.1 s**, **15.7 s + 1.2 s** and **16.4 s +
1.2 s** from the rebuilt files, and **24.0 s + 4.0 s** taken while
PyInstaller was still finishing — which is why the wait is quoted as a range and not a promise. Which
of those two readings belongs to whom is the reason `_process_age_seconds()` (GetProcessTimes /
`/proc/self`) and `_unpack_seconds()` (the ctime of `res_dir()`) are two measurements and not one
sum: the bootloader unpacks in a *parent* process, so his own age cannot see the copy at all.
`JARVIS_BOOT_PROBE=1` makes `main()` write
`jarvis-boot-probe.txt`, print the path and **return before it builds an app**, so the shape of a
build that lives in a temp folder is readable without watching it: which of the three folders
answered, whether the config was read or seeded-and-written, how many pictures and models were
found, and which Piper folder held the program (`[program here]` / `[folder, no program]`).

**`jarvis.deb`** (`make_deb.py`). It stages the install tree (`jarvis.py`, `README.md`, the art, the
models, the portable half of `JARVISBUND/piper` — the `.onnx` voices and `espeak-ng-data`, not
`piper.exe` — the hand model and a **Linux-shaped** `config.json`) and then asks WSL to copy it onto
its own ext4 and pack it with `dpkg-deb --root-owner-group`. Nothing is installed, no system folder
is touched, `apt` never runs. Two lessons earned the hard way: `/mnt/c` reports mode **0777** for
every entry and `cp -a` keeps it, and dpkg-deb **refuses** a `DEBIAN` folder above 0775 — so the
modes are rebuilt from the tree's shape (`find . -type d -exec chmod 0755`) rather than trusted from
Windows; and a Debian version may hold no space, underscore or colon, so `deb_version("MK_85_FINAL")`
is **`85.final`** while `MK 85-2` stays `85-2`. The architecture is read from the packing machine
(`dpkg --print-architecture`), not guessed. The key now travels by default, like the stick and the
exe — a JARVIS with no ears is a broken program to a friend who cannot paste one — and `--no-key`
builds the key-free version. Without a Linux `piper` binary he is not silent: `--piper PATH` (or
`JARVISBUND/piper-linux/piper`) gives him the neural voice, and until then the next rung speaks.

**Linux is a platform, not a refusal.** `IS_LINUX`/`OS_LABEL` and `linux_bin_name()` replaced the
bare `.exe` suffixes and the `IS_WINDOWS and …` gates, and every readout asks the kernel:
`_proc_physical_cores()` (8 logical, two hyperthreads each → **4**), `_proc_uptime_seconds()`,
`_linux_pretty_name()` (Ubuntu introduces itself with its own `PRETTY_NAME`, not a guessed one),
`_linux_hid_counts()` (cut at `Handlers=`, because counting the whole `H:` line found the first
keyboard and no second), `_linux_usb_count()` (`^d+-[d.]+` — `2-1.3:1.0` is an *interface* and `usb1`
is a root hub, so neither is a device), `_linux_com_count()` (blank, not `"0"`, when there is no
serial port, exactly as Windows leaves it). The microphone is `arecord -q -t raw -f S16_LE -r 16000`
feeding the same ring buffer waveIn fills (`audio_recorder()`), playback is
`pw-play` → `paplay` → `aplay`, a screenshot is `gnome-screenshot` / `spectacle` / `import` / `scrot`,
the clipboard is `wl-paste` → `xclip` → `xsel`, and a power request reads `shutdown`'s **exit code**
back instead of assuming it worked. Pointer motion and clicks are ctypes on **libX11 + libXtst**
(no pip package, no helper binary): `_x11()` opens a display because that is the only test that means
anything — a headless ssh session has both libraries and no `DISPLAY`, and says
`no X11 display (DISPLAY is unset) - start me from a desktop session, not over ssh`. `XQueryPointer`
takes **nine** parameters; declaring six killed the call with a `TypeError` before X11 was ever asked.
Hand tracking ships **off**: the `.task` file travels with him, and until mediapipe and opencv exist
the status line names that instead of opening a camera it cannot read.
**eSpeak is the fifth rung** — `piper → edge-tts → pyttsx3 → espeak → sapi` — because the Windows
voice could never be reached here: `espeak_program()` returns `""` on Windows (it has a built-in
voice; Linux does not), finds `espeak-ng` then the older `espeak`, picks `-v el` for a Greek answer and
`en-gb` otherwise, clamps the speed knob into what the program accepts, and passes the sentence after
a literal `--` so a dash is never read as an option. `no_voice_found_text()` now says, in Greek or
English or on a Linux box, *"…Linux has no built-in voice to fall back on, so I would be silent"* and
names the three ways to fix it. And because Ubuntu's Python 3.14 ships **no tkinter** — the WSL box that
packed this `.deb` is that machine, and it is the traceback a friend with a slim install gets — Tk
became the one missing dependency JARVIS names instead of crashing on: `main()` prints the
interpreter's own error, the fix for the platform it is standing on (`python3-tk` under apt here, a
Python that ships tkinter on Windows) and leaves with code **1**. The boot probe runs *before* that
check, so a box that cannot draw can still be measured.

**Verification — 984 checks, 0 failures.** New section 15 (**66 checks**) proves each shape against
a real folder: the three answers of `paths_report()`, a fixture that genuinely cannot take writes (a
path *under a regular file* — refused on both platforms, where a `chmod`-shaped fixture is not),
seeding from a shipped `config.json` in a temp `RES_DIR`, `--`-quoting and the rate clamp on the
captured eSpeak command line with `subprocess.run` stubbed, the kernel readers against `/proc` and
`/sys` fixtures, `deb_version()` for all four stamp shapes, the probe's `main()` early exit
guarded by a `JarvisApp` that **raises** if `JARVIS_BOOT_PROBE` ever opens a window, and the same
`main()` called with Tk taken out of the module: exit code **1**, the refusal carrying the
interpreter's own error and *this* platform's own fix and not the other one's, and the probe still
answering when there is no Tk to be found. Two fixtures were wrong before they were right: a colon
(`2-1.3:1.0`) is not a legal Windows directory name, so that entry is supplied through `os.listdir` —
which is also what makes the check bite, since a real interface folder carries its own `idVendor`; and
the Linux voice message legitimately contains the words *"no built-in voice"*, so the check against a
promise of one had to be written the other way round.

The section was then run for real on the other platform, from inside the packed tree: `RELEASES/jarvis.deb`
(moving from `dist/` is `MK_85_FINAL-1`'s doing) extracted in WSL (Ubuntu 26.04, **Python 3.14.4**, and no
`tkinter` in that interpreter at all), with
its own writable copy and a second copy `chmod 555`'d to be the install. The writable shape keeps all
three folders in one place and is not seeded from itself; the read-only one prints
`(I cannot write in my own folder, so my settings live here instead)`, puts its settings in
`~/.local/share/JARVIS` and seeds the key from `/usr/share/jarvis/config.json`. Both read the same
kernel truth: 4 physical cores, `Ubuntu 26.04.1 LTS` from `PRETTY_NAME`, uptime off `/proc`, blank and
not `"0"` for the USB and serial counts on a machine that has none, and every refusal named — ALSA
(`none of pw-play, paplay, aplay is installed - apt install alsa-utils gives you aplay`), the
microphone, eSpeak's absence, and the two lines Tk itself is now worth. `hud_calm_fps` is still **12**,
and the panel did not change by one pixel.

### 7.56 *"it kept popping out command linus on top of jarvis"* — hidden helpers, `RELEASES/`, and his own icon (`MK_85_FINAL-1`)

He ran the exe, and it worked: *"Fix that as it is a very unpleasant user
expeirience. If you want run them on the background but that is too far. Make a
new folder on the project called "RELEASES". That is where you put them. Give him
a futuristic app icon that fits him well. The real issue here is the command line
thing."*

**Why a windowed exe still gets consoles.** `--windowed` means JARVIS himself has
no console. It does not mean his helpers have none: on Windows, a console
program started by a process that has no console gets **a new one**, drawn on top
of whatever is on screen. So every helper was a black rectangle — `piper.exe` once
per chunk of voice, PowerShell for a temperature and for a clipboard read,
`nvidia-smi`, `cmd.exe` for a power request, `arecord`, a launched program, the
Chrome worker. Counting them in the shipped file: **23 sites** started a child and
only **5** said anything about a window. The five that did used a literal
`0x08000000`, which is why the other eighteen were invisible to a grep for the
flag.

**One rule instead of twenty-three.** Nothing in `jarvis.py` calls `subprocess`
directly any more. Everything goes through three wrappers —
`_sub_run`, `_sub_popen`, `_sub_call` — which do `kw.setdefault("creationflags",
NO_CONSOLE)`. `setdefault` is the whole design: a call site that names its own
flag keeps it, which is exactly how Chrome's `DETACHED_PROCESS` survived a sweep
that changed the other twenty-two, and why the guard needs no exception list. On
Linux `NO_CONSOLE` is `0`, and `creationflags=0` is legal there — a non-zero value
would raise.

**Proof, not a promise.** A hidden helper must still be a helper, so the suite
starts **real** ones through the wrappers (`cmd.exe /c echo jarvis`, never
`sys.executable`, because in a one-file build that is JARVIS himself and a
self-test must never start a second panel) and asserts the exit code, the captured
stdout and the pipe handed back. Then an `ast` walk of the shipped file fails the
build if a raw `subprocess.run/Popen/call` ever comes back, and a recorder proves
each wrapper actually passes the flag. And because "trust me, no window" is not a
diagnosis, ⚙ SETTINGS says which rule is in force on this platform, names the
helper it last ran with the moment and the flag it was given, and has a
**Test: run a helper hidden** button that starts one and reports
`exit 0, read b'jarvis' in 0.42 s, no window`.

**`RELEASES/`.** Both builders now write there — `make_exe.py`'s `--distpath` and
`make_deb.py`'s `DIST` — and the files he could not find are already moved into
it. A suite check reads both builders' source for the path and fails if either
still says `dist`, and another fails if an `.exe` or `.deb` is left behind in the
old folder.

**His own icon, drawn from his own panel.** `_mk85f1_gen_icon.py` is pure standard
library, the same rule the hologram art is under, and it does not invent a logo:
it renders the reactor at rest with the geometry `jarvis.py` uses — rim at
`0.985 R`, the three dashed orbits at `f = 0.30 / 0.48 / 0.68` flattened
`0.34 / 0.46 / 0.24` and swept `225 / 195 / 165` degrees, the parallels split by
depth so the front half is lit and the back half is a suggestion, the core at the
measured `0.11 R`, in `#57a6c6` and `#94d8f8` on the `#04101a` plate. It works at
512 and box-filters down, because a hairline that is drawn at 16 px is a smudge.
The first render was a **wireframe Earth with a bright eye in it** — uniform
parallels (the target he rejected), a flat core too large for the light around it,
and orbits built by misreading the panel's flattening ratio as a rotation angle.
The second read as a globe; the third, after the mesh went quiet and the bloom
went up, reads as a light source inside a cage, which is what the panel is. The
contact sheet at 16/24/32/48 is the proof that matters: at 16 px it is a point of
light on a dark plate, and that is what a taskbar thumbnail is.

Two jobs, two shapes. `--icon jarvis.ico` gives the **file** its picture in
Explorer, on the desktop and in the Start menu. A copy of `jarvis.ico` **and**
`jarvis_icon.png` also rides *inside* the payload, because the running panel needs
one: `apply_window_icon()` hands the `.ico` to `iconbitmap` (the taskbar button
and Alt-Tab) and the `.png` to `iconphoto` (every window's own corner, and what a
Linux panel reads). Until now his panel is borderless, so the icon showed only
there — and it was Tk's feather. `paths_report()`, which the boot log prints and
SETTINGS repeats, gained an `icon` line naming which files were found and whether
they reached the window, and the suite asks the **live** app for its own verdict
rather than opening a window to agree with the test. The `.deb` installs
`jarvis_icon.png` as `usr/share/pixmaps/jarvis.png`, with the old
`hologram/head.png` fallback and an honest NOTE if neither is present.

The deb's version arithmetic follows the stamp, so the next build is
`Version 85.final-1` — still legal to `dpkg`, still his name.

**The `.deb` that three installers called corrupted.** He tried it on MX Linux:
*"via discover it wouldnt load and via gdebi package installer it said could not
open jarvis.deb the package might be corruptedd or you are not allowed to open the
file. On command line it said file unsupported"*. The file was not corrupted, and
it was not a permission. A `.deb` is an `ar` archive of three members — an
uncompressed `debian-binary` marker, then a `control` body and a `data` body — and
reading the shipped one's own 60-byte headers gave
`debian-binary`, `control.tar.zst`, `data.tar.zst`. The builder had run
`dpkg-deb --build` with no `-Z`, and the packer on this machine is **dpkg 1.23.7
on Ubuntu 26.04**, which has started defaulting the bodies to **zstd**. `dpkg -i`
speaks zstd; **apt does not** — and Discover, GDebi and the MX Package Installer
all hand the file to apt, and Debian-stable apt predating zstd answers with exactly
those three different wordings for the same fault. So the package was written in a
language his installers could not read, and the only thing on that box that could
open it was the one tool nobody double-clicks.

**Fixed by naming the algorithm, then checking the answer.** `make_deb.py` now
builds with `-Zxz --uniform-compression`, and xz is what Debian's own archive has
used since Jessie, so every apt of the last decade reads it; the override is an
environment variable (`DEB_COMPRESSION=gzip`) because gzip is even older. A flag is
a request though, so the builder now reads the finished file back with its own
`ar` parser — `deb_members()` walks the headers with no dpkg and no WSL, and
`deb_compression_ok()` refuses anything whose first member is not `debian-binary`
or whose bodies are not `.xz`/`.gz`. If a future dpkg ignores the flag, or a friend
packs on a distro that defaults to zstd again, the build **stops** and names
`DEB_COMPRESSION=gzip` instead of handing over a file three installers will each
call broken. Measured after the change: **161.5 MB** against the zstd file's
**162.6 MB** — xz is 1.1 MB *smaller* here, so readability cost
nothing. Proven in WSL without installing anything: `ar t` lists the three members,
`xz -t` verifies both bodies, and `dpkg-deb -x` plus `-e` on a `chmod 0555` copy
unwraps **760 files** and the control stanza. The install line the builder prints
is now `sudo apt install ./jarvis.deb`, and Discover/GDebi are named as working
options rather than guesses.

**How it was proven.** Suite section 16 is 21 checks: the AST walk, the per-helper
wrapped checks (`_synth_piper`, `_speak_espeak`, `_read_temps`, `alert_chime`,
`_launch`, both screen and clipboard captures), the recorder, the real hidden
children, and the settings line. Section 17 is 29 more: the `.ico` directory
parsed entry by entry with every offset checked to lie inside the file, the sizes
a shell asks for, the 128 and 256 entries verified as PNG, the PNG header read as
`256×256, 8-bit, colour type 6`, `icon_files()` finding both without being told
where the program lives, the live panel's own verdict, the report's icon line, the
same code pointed at an empty folder to prove it says *"Tk's own feather icon is
showing"* instead of claiming success, and the three builders read for the icon,
the payload and the `RELEASES` path. Seven of those 29 are the package itself: the
builder names xz, the builder reads the archive back, an `.xz` and a `.gz` body
list pass, the exact `control.tar.zst / data.tar.zst` list that broke MX is refused
**by name**, a file that is not an `ar` archive at all is refused, and the `.deb`
actually sitting in `RELEASES` is opened and judged. `hud_calm_fps` is still **12**.

## 8. Troubleshooting

| Symptom | Fix |
|---|---|
| **MX Linux / Discover / GDebi says the `.deb` is corrupted, "not allowed to open the file", or "unsupported via command line"** | The package was fine; it was written in an algorithm their apt does not speak. A `.deb` is an `ar` archive of a `debian-binary` marker plus a `control` and a `data` body, and `dpkg-deb --build` with no `-Z` on a current Ubuntu (dpkg 1.23.7 here) makes those bodies **zstd**. `dpkg -i` reads zstd, **apt does not** — and Discover, GDebi, the MX Package Installer and `apt install ./x.deb` all read through apt, which is why the same file got three different wordings for one fault. Fixed in `MK_85_FINAL-1`: the builder names `-Zxz --uniform-compression`, then parses the finished file's own member headers (`deb_members()` / `deb_compression_ok()`, no dpkg involved) and **stops the build** rather than shipping a package older than zstd cannot open. To check the file in your hands without installing anything: `ar t jarvis.deb` must print `control.tar.xz` and `data.tar.xz`; if it prints `.zst`, rebuild with `python make_deb.py`, or set `DEB_COMPRESSION=gzip` for a box older still. The xz file is also 1.1 MB *smaller* than the zstd one was (161.5 MB against 162.6 MB). §7.56 |
| **A black command window keeps flashing over the panel while he talks or reads a temperature** | That was `MK_85_FINAL`, and it is fixed in `MK_85_FINAL-1`: a `--windowed` exe has no console, so Windows gave every helper it starts — `piper.exe`, PowerShell, `nvidia-smi`, `arecord`, `cmd.exe`, a launched program — a fresh one. Nothing calls `subprocess` directly now; the three wrappers put `CREATE_NO_WINDOW` on every child unless the call site names its own flag. **If you are still seeing it, you are running the older exe** — rebuild with `python make_bundle.py && python make_exe.py` and read the new file in `RELEASES`. To check the one you have: ⚙ SETTINGS has a **Test: run a helper hidden** button and a line naming the helper that last ran. A suite check fails the build if a raw `subprocess` call ever comes back. §7.56 |
| **His icon is a blue feather, or a blank square** | The feather is Tk's default, and it means the icon files did not reach him. `jarvis.ico` and `jarvis_icon.png` are drawn by `python _mk85f1_gen_icon.py` (about nine seconds, standard library only) next to `jarvis.py`, and `paths_report()` — the boot log and SETTINGS — prints an `icon` line naming which files it found and whether they reached the window. Inside `RELEASES/JARVIS-MK_85.exe` both are packed, so a file that shows the feather was built before them; beside a stick, they have to be copied like everything else. A blank square in Explorer is a different fault: an `.ico` whose entries point past the end of the file, which suite section 17 checks entry by entry. §7.56 |
| **I double-clicked `JARVIS-MK_85.exe` and nothing happened for twenty seconds** | That is the unpack, not a crash. One file carries ~196 MB (368 hologram PNGs, 23 `.glb` models, both Piper voices and the phoneme table), and PyInstaller's bootloader writes it all to a temp folder *before* `jarvis.py` runs a single line. Measured on this machine with the probe, five starts: **13.8 s unpack + 0.8 s of his own start**, **15.0 s + 1.1 s**, **15.7 s + 1.2 s**, **16.4 s + 1.2 s**, and **24 s + 4 s** taken while the builder was still running — so about **sixteen seconds on a quiet disk**, and half a minute when something else is using it. All of it happens before any window exists, and the loading screen you then see is his, not an installer's. It is cold every time (the temp folder is deleted on exit); the folder copy in `JARVISBUND` pays only the interpreter-plus-file part, because there is nothing to unpack. If it takes *minutes*, the disk is the problem, not the build — and if it ever opens and then closes, run it from a command window once and read the line it prints on the way out. §7.55 |
| **I edited `config.json` and my change is gone — or the exe writes its settings somewhere I cannot find** | He is not editing the file you think he is. `MK_85_FINAL` resolves three folders and prints all of them: **program** (where the exe or `jarvis.py` sits), **art/assets** (the read-only payload, which is inside the exe when frozen), and **settings** (the file he actually writes). When the program folder cannot be written — Program Files, a read-only stick, `/usr/share/jarvis` after the deb — his settings move to `%LOCALAPPDATA%\JARVIS` on Windows and `~/.local/share/JARVIS` on Linux, and the file you opened beside the exe stays a **shipped copy** he only *seeds* from. The four lines he prints — `started as`, `program`, `art/voices`, `settings`, plus `(I cannot write in my own folder, so my settings live here instead)` — are in the boot log as `SYSTEM` entries on a packed or installed build (a plain script run keeps them to itself, because then all three are the same folder), and ⚙ SETTINGS repeats them under the **Panel heartbeat** block so you can read them without restarting. Edit the `settings` path those lines name. §7.55 |
| **The `.deb` installed fine but he speaks like a robot, or not at all** | On Linux that is two different faults, and his voice line names which one made each answer. The package ships the `.onnx` voices and the phoneme table, but **not** a Linux `piper` *program* — the release binary has to be put in at build time (`python make_deb.py --piper PATH`), so out of the box he falls through Piper to **eSpeak**. eSpeak is a real fifth rung, not a stub, and it is intelligible; if it is not installed either, `no_voice_found_text()` tells you he *would be silent here* and names the three fixes (`apt install espeak-ng`, or `--piper`, or the network voice), because Linux has no built-in voice to fall back on the way Windows does — a Windows copy of that message would be a promise this platform cannot keep. §7.55 |
| **"give me a click" / "move the mouse" answers *no X11 display (DISPLAY is unset) - start me from a desktop session, not over ssh*** | Honest, and correct: his pointer and clicks are X11 (`libX11` + `libXtst`, `XQueryPointer` and synthetic button events), which only exist inside a graphical session. Over `ssh` without forwarding, or on a Wayland-only desktop with no XWayland, there is no pointer to warp, so he says so instead of reporting a click that never happened. Start him from the desktop itself, or forward X. If `DISPLAY` *is* set and it still refuses, the missing library is named in the same line — install what it says rather than guessing. §7.55 |
| **Hand tracking does nothing on the Linux install** | It is off by design until the two libraries exist. MediaPipe and OpenCV are not in the package (they are hundreds of MB and the `.deb` is a voice assistant, not a wheel), so `hand.start()` refuses and the HUD/STATUS line says *why* instead of opening a camera he cannot read. Install `mediapipe` and `opencv-python` into the Python he runs and the switch becomes live; the webcam model file (`hand_landmarker.task`) already shipped with the package, so there is nothing else to fetch. §7.55 |
| **He answers in Greek although you spoke English — a search for a Greek title came back as a Greek paragraph, spoken** | `MK 85-2`: the language test used to count Greek letters in the **whole** sentence, and one letter switched him, so the title you were asking *about* became the language he answered **in**. Now quoted matter is stripped first (`language_carrier()` removes `"…"`, `“…”`, `«…»`) and only what is left votes; single quotes are deliberately not stripped, because Greek forms write `Α' Γυμνασίου` and an unpaired apostrophe would eat half a real sentence. Prove you run it: FIRST SYSTEM line `(build MK 85-2)`, and ⚙ SETTINGS → **Barge-in status** / the voice lines report what is actually loaded. If it still flips on a sentence with **no** quotes in it, that is not this bug — say it in Greek on purpose, or set `"language": "en"` in `config.json` to pin him. §7.54 |
| **His Greek reply is spoken in the English voice and drags — 15 s of audio for eleven words** | That was the single-voice path: the English phoneme table reading Greek letters produced **4× the audio** (measured on the same eleven words: 15.77 s against 3.86 s from the Greek voice). `MK 85-2` gives him a **second Piper model**, chosen by the answer's own letters, one voice per answer. Put `el_GR-rapunzelina-medium.onnx` (62,950,044 bytes) beside `piper.exe` and he finds it on his own; to pin a different file use ⚙ SETTINGS → **Greek voice** + APPLY (`piper_model_greek`). Press **Test Greek voice**: it renders the eleven words, reports the render seconds and the audio it measured and plays the clip. If the button says *"Piper is not the engine (edge-tts), so no ONNX voice serves Greek"*, no `.onnx` will help — that engine needs its own `el-GR` voice instead. §7.54 |
| **"NONONONO do not speak" did nothing — with `MIC: MUTED` he just had to be waited out** | Real, and not a tuning problem: the barge watcher was the **only** thing in the program that ever stopped a sentence, and it stands down while the microphone is switched off, because a muted panel cannot hear him. `MK 85-2` adds **Ctrl+Shift+Q** (and the VOICE button stops the sentence already in the air when it goes silent) on every engine, muted or not. The log prints the mechanism it used — `Stopped - Ctrl+Shift+Q: winsound purged, 2 speech process(es) killed` — so a silence is verified, not claimed. Escape is still **not** the key: it must never close a fullscreen panel that holds the focus (§7.29). The deck's BARGE lamp now says *why* it is not listening: `off`, `mute`, `local`, `no mic`, `on`. §7.54 |
| **He answers an order with a hardware readout — "do not speak greek your voice is…" → "Listening is switched off, so nothing is turned into words"** | `MK 85-2`: `\bvoice\b` is the microphone readout's trigger word and your sentence merely contained it. A readout answers *"how is my mic doing"*, never *"do not do that"* — `_READOUT_ORDER_RX` (whole-word `do not / don't / never / stop / quit / cease / enough / no need / cut it out`) now stands in front of every readout branch. Fourth entry in this file's substring family after ho-LOG-ram, `scrollTop` and `\bos\b`; if a command of yours is being eaten by a readout, the fix is the same shape — whole words, and check the **routing** side first. §7.54 |
| **"He did not answer three times in a row" — the log reads `JARVIS: gemini-3.6-flash did not answer (timeout, 15.1s)`, then `… (overload, 2.6s)`, then a canned apology** | `MK 85`: that was four separate causes, none of them your key and none of them the models. (1) The **ceiling** sat *under* the truth: `ai_timeout` was 15 s while the models that answer do it in **0.6–2.4 s** and the ones that fail do not fail fast — they **hang**. (2) The **whole-question deadline** was 30 s, which funds exactly **two** hops, so the walk spent everything before reaching a model that could answer; it is 40 s now, and `ai_max_models` is 4. (3) **Both heads of the cascade were 503-and-hang magnets** (`gemini-flash-latest`, `gemini-flash-lite-latest`) and the name that answers every call, `gemini-3-flash-preview`, was not in the table. (4) The **thinking dial was `low`, not `minimal`** — same model, same question: 2.68 s and 260 hidden tokens against **0.81 s and 0**. So if your `config.json` still says `ai_timeout: 15`, this build **rewrites it and tells you** (see the next row). Prove you are running it: the FIRST SYSTEM line must read `(build MK 85-1)` (the boot line still says *MK 85 fully operational*, because a patch does not move the generation), and ⚙ SETTINGS → **TEST MY BRAIN NOW** must come back with `Last answer: gemini-3-flash-preview in 1.2s (1 attempt(s))`. If it names a model and a time over 10 s, that is a *different* fault — the answer is in `ai_deadline`, not the key. §7.52 |
| **The log says “Wake listener: removed from the Windows startup list.” and it comes back every start** | `MK_85_FINAL-18`: the login entry is owned by **two** switches — `use_wake_word` and `wake_in_background` — and the wake word is also stored in the **active profile**, which is re-applied at boot *after* `config.json` is read. A profile written by an older build carried `use_wake_word: false`, so the file was overridden no matter what you edited, and JARVIS kept deleting its own login entry to avoid an open microphone for a disabled feature. This build repairs such a profile **once** (stamp `wake_version: 15`) and names it in the boot log: `A profile written by an older build overrode my wake word, so I repaired it: profile 'JARVIS owner': use_wake_word false -> true`. The repair is one-time, so a switch you turn off afterwards stays off. If you do not want to reinstall: open **⚙ SETTINGS**, tick **Require it for voice** and **When my panel is closed → Keep listening for my name**, then **APPLY** — that saves the file and mirrors the change into the active profile in one step. Prove it: `reg query HKCU\Software\Microsoft\Windows\CurrentVersion\Run /v JARVISWake` must return a value ending in `--wake`. §7.55 |
| **"Half the time he doesn't answer at all"** | `MK_85_FINAL-17`: the key and the models were fine — the **wait budget** was the fault. `ai_deadline` is the whole ask and `ai_timeout` is one model; a file carrying 9 s for the whole ask cannot survive a single 12 s attempt, so the first slow model spent everything, the fallbacks were never asked, and the panel stayed silent. Measured on this key: **4 of 6** questions unanswered at 9 s, **8 of 8** answered at 40 s. This build repairs a budget shorter than one attempt when the file loads (the boot log names the number that moved) and rests a timed-out model for 15 minutes instead of 2, so it is not paid for every other question. The knob is ⚙ SETTINGS → **"Seconds I wait for my online brain"** (40 shipped). Prove which fault you have: a slow model logs `gemini-3-flash-preview did not answer (timeout, 12.0s)`; a rejected key logs `(http, 0.3s)` with 401/403 on the first hop and never any answer. §7.52 |
| **I raised a ceiling in SETTINGS and it is back at the old number / he still cuts off at 15 s on a build that says 12** | Nothing is reverting your file — `load_config()` merges what you saved *over* the new defaults, which is right for a choice you made and wrong for a number `jarvis.py` itself once shipped as its default. `MK 85` writes those superseded pairs down twice and fixes them **on load, out loud**: `STALE_DEFAULTS` (`ai_timeout 15 → 12`, `ai_deadline 30 → 40`, `piper_sentence_silence 0.35 → 0.24`) and `STALE_BRAIN_MODELS` (`gemini-flash-latest` / `gemini-flash-lite-latest` → `gemini-3-flash-preview`). It fires on the **exact old value only**, and only when the *file* carries the key — so a ceiling you moved yourself (`ai_timeout: 25`) is a preference and stays untouched. Read the boot log: every value that moved is named (`config.json carried an old default, so I updated it: ai_timeout 15s -> 12s …`) and the CONFIG boot stage prints `, N value(s) upgraded`. If a line you expect is missing, your file does not carry the old value — check it with a text editor. §7.52 |
| **"The voice is alright but the flow of it is dookie" — he pauses, or runs out of words mid-answer** | `MK 85` measured the shape instead of arguing about the timbre, and the deck now shows which of the two faults you have. Look at the bottom `OUT` line while he talks: `OUT piper · SPEAKING · 2 RENDER(S) · 0 WAIT(S)`. **Waits are holes of silence** — a render that did not finish before the clip it was covering stopped playing. `0 WAIT(S)` means the pauses are *pauses* (see the next row); `4 WAIT(S)` means this machine cannot render his voice fast enough. Since this build a sentence is no longer the unit of work: an answer is cut into chunks of up to **3 sentences / 42 words** (the first chunk stays one sentence so he is not silent for four seconds before saying anything), which took a 56-word answer from **5 renders and 1 hole** to **3 renders, first sound 1.23 s, 0 holes**. If you are on an older build none of this applies — one `piper.exe` call per sentence paid ~1.2 s of model reload each time. §7.52 |
| **He leaves almost half a second of silence after every sentence** | That is the gap, not a stall: `piper_sentence_silence` was **0.35**, which reads as a **0.48 s** tail off the WAV headers — nearly three seconds of dead air on a six-sentence answer, half of it after he had finished speaking. `MK 85` ships **0.24** (piper's own default is 0.2) and measured the gaps down from 0.47–0.51 s to **0.35–0.41 s**. There is no slider for it: set `"piper_sentence_silence": 0.2` in `config.json` for tighter still. A file written by an older build still carries `0.35`, and this build migrates exactly that value and says so in the boot log. If your `OUT` line shows `0 WAIT(S)` and the pauses still bother you, this is the number to move. §7.52 |
| **My voice-speed setting does nothing on the Piper voice** | Fixed in `MK 85`: the **voice speed** slider (−5…+5, `voice_speed`) finally reaches this backend, converted to piper's `--length_scale` inside the band that was measured to work (**0.90–1.10** — below 0.90 he stopped getting quicker, above 1.10 he started to drawl). A captured command line proves the flags land: `--sentence_silence 0.24 --length_scale 1.0`. On an older build the slider only moved pyttsx3/edge-tts, so nothing happened. §7.52 |
| **He will not let me interrupt / he cuts himself off because of his own voice** | `MK 85` added **barge-in** (`barge_in`, on by default) and it needs two passes because a microphone next to a loudspeaker hears *him*: pass one measures his own echo while he speaks and sets the gate, pass two goes quiet and reads the mic against **real silence**. `MK 85-1` fixed *where* he goes quiet — see the two rows below for "he repeats what he said" and "he cuts himself off". Tune it with ⚙ SETTINGS → **Stop talking when I speak over me** and **Over-voice gain** (`barge_gain`, 1.7; *cuts me off easily ↔ I must be louder*), then press **Test: speak over me** (its log lines are headed `Barge-in self-test:`) — it speaks a fixed sentence and reports which pass it reached, and it refuses to run silently: if barge-in is off, the mic is muted, the engine has no interruptable playback, or the recognizer is not on the cloud leg, the button names which. The tallies are on the deck (`BARGE on · 4 PROBE(S) · 1 STOP(S)`). He needs the cloud speech leg to hear you mid-sentence, so a local-only microphone is a no by design, not a bug. §7.52, §7.53 |
| **Talking over him does nothing, or he repeats the sentence he just stopped** | Both halves of the MK 85 complaint, and `MK 85-1` repaired them with two different causes. **"…repeats what he said"** was the arbiter, not the loudness: MK 85 purged `winsound` mid-word to measure, and since a purged clip has no saved position it could only hand the player the **whole** sentence again — so every listen cost a sentence said twice. The listening now happens in the **gap between sentences** (`_listen_gap`), where being quiet is free; nothing is purged to find out who was loud, and `interrupt()` is the only thing that stops a clip. **"Talking over doesnt work"** was the order of the decisions: "ask for a listen" was judged on a short tail and "clearly you, stop" needed an unbroken streak no person talking normally can hold, so any rise big enough to interrupt was grabbed by the ask first and the direct cut was unreachable. The evidence is now a **duty cycle** (what share of the last 0.8 s sat above his own live echo), certainty is judged **before** an ask, and the variation floor came down to **0.16** because a voice over a loudspeaker is still partly that loudspeaker. Prove you run it: FIRST SYSTEM line `(build MK 85-1)` (boot line still *"MK 85 fully operational"* — a patch does not move the generation). Press **Test: speak over me**; a healthy answer reads `it worked - I stopped talking after 0.8s` with **no listen asked**, and the deck tally moves a `STOP`, not a `PROBE`. If he still never stops, raise **Over-voice gain** is the wrong knob — check `Barge-in status` names the microphone and the gate; a fan or his own echo that keeps cutting him off means the gate is set from too quiet an echo. §7.53 |
| **The waveform on the deck is flat while he is talking / I cannot tell if the panel is dead or the room is quiet** | Two answers, both on screen. While he speaks, the scope plots the loudness windows read off the WAV files Piper *already rendered* for this answer and the caption says `MY VOICE ▸ PIPER · 41 W`; the moment he stops, the microphone takes over and names its own reason. When there is nothing to plot he draws a line on the frame's floor and writes the cause beside it (`NO FEED ▸ the microphone is muted (MIC lamp is OFF)`, `NO FEED ▸ the windows recognizer returns text, not samples`). The trace is normalised against `max(peak, gate)` and prints its own ceiling, because a quiet room plotted against 32768 is a flat line that means *the room is quiet*, not *the panel is dead*. If he will not hear you at all, the RIGHT column reads top-down *heard → recognising → answered*: `HEARD 4 WORD(S) · 350 MS · engine cloud …` versus `NO ANSWER · HTTP 503 · engine cloud` is the difference between "he heard me and ignored it" and "the leg failed". §7.52 |
| **He answers a page command with your own Windows version — "click the first result from the official zorin os" came back as "You are running Windows 11 build 26200."** | `MK 42-20`: the page never moved because a *different* skill answered. `os` has been the switch that opens his operating-system readout since `MK 42-18`, and `MK 42-19` tried the page commands **after** the hardware readouts — so the word sitting inside the NAME of the site you pointed at hijacked the sentence. Since this build a page command is routed before anything that reads a sensor, and a machine readout steps aside when the sentence says search, browse, click, download, install, scroll, visit, site, page, result or video (as whole words, which is why `os` alone and "what os is installed" still read *your* machine). On `MK 42-19` or older the only workaround is to leave the name out — "click the first result". Update, Stop, then Run (F5) and the FIRST log line must read `(build MK 42-20)`. §7.51 |
| **"what can I click" / "click 2" / "scroll down" answers that the window is not open, or that browser control is off** | `MK 42-19`: he will not summon a browser behind your back, so both refusals are the honest answer, and each one names the switch. Say **"browser control on"** (or ⚙ SETTINGS → BROWSER CONTROL, tick it, APPLY) and then **"search for something"** or **"open youtube"** — the page has to exist before it can be read. If the status line under that block already says `browser control on`, read the rest of it: it carries `page: …` when the page has answered and the exact reason when it has not. Anything older than `MK 42-19` has no page commands at all — the FIRST log line must read `(build MK 42-19)`; Stop, then Run (F5). §7.50 |
| **The numbered list does not match what you see, or `click 2` pressed the wrong thing** | `MK 42-19`: the numbers come from the page's own geometry (a link's centre in the page), never from the picture on your screen, so a list you heard a minute ago can be stale — anything that moves the page throws it away and the next "what can I click" re-reads it. Ask again after scrolling, and remember two filters that are deliberate: things off-screen are not listed, and anything smaller than 8×6 px is not clickable. The tell is `page: 5 clickable, viewport 1280x800, scrolled 40 of 6000` — if the count is lower than what you see, the rest is outside that viewport. §7.50 |
| **"click the Sign in button" clicks nothing, or a different thing than you meant** | `MK 42-19` fixed this: the name lookup crashed on its own punctuation-stripping (`re.sub` was handed a word *list* instead of a string), so every named click died and only `click <number>` worked. Update and it scores exact / substring / word-overlap instead, and when several results share a caption he says *"the first of 6 with that name"* rather than guessing. Name fewer words, or use the number. §7.50 |
| **The mouse wheel over his browsing picture does nothing** | `MK 42-19`: one notch is sent as 120 CSS pixels of `window.scrollBy` on its own thread — the picture is a screenshot, so a wheel message aimed at it would move nothing and the page itself has to scroll. It only works while the preview window is up and browser control is on (`if not self.active: return` is the first line of the handler). A successful roll leaves no log line; the proof is the picture itself, which he re-grabs 250 ms later. If it fails, the reason is written on the preview window's own status line (`the wheel did not reach the page: …`), and ⚙ SETTINGS → BROWSER CONTROL carries a `page: …` line, which is the fastest proof that he and the page are still talking. §7.50 |
| **His answer stops in the middle of a sentence — "My apologies, George, it seems I had a"** | `MK 42-18`: there was a wall and nothing told you it was there. Every brain answer is capped in tokens, and until this build the cap was **300 written into the code** — while the thinking models (`gemini-3.x`, `gemini-2.5`) spend that *same* allowance on hidden reasoning, so the visible sentence starved. Raise ⚙ SETTINGS → ANSWER LENGTH → **"Tokens one answer may use"** (default 900, 128–2000 on the slider), press APPLY — he rebuilds the brain, no restart needed. If a line of his still stops short, that same panel now says **"It was CUT OFF at 900 tokens - lift the slider above."** instead of finishing silently. If it is his **voice** that stops mid-answer while the log shows the whole sentence, that is a different fault: a sentence whose pre-rendered audio failed used to be skipped, and since this build it is re-rendered on the spot. §7.49 |
| **"os" (or "windows 11", "linux", "build number") gets a question back instead of a hologram** | `MK 42-18`: the OS trigger only accepted the *phrases* "operating system" and "os version", so the bare word you actually say matched nothing and the sentence fell through to the online brain. Any `MK 42-17` or older is the same. Say it again after updating and the window opens; the readout comes off your own machine ("You are running Windows 11 build 26200"), so it works with the internet down. If a hologram still never appears, ⚙ SETTINGS → **"Preview the hologram"** prints why (OFF / no pictures / window not created / see-through unsupported) — never a silent no. And if the words work but the machine is missing, `hologram/os.png` did not come along: ask **"what holograms do you have"** and he counts what is really on disk. §7.49 |
| **The panel looks pale, washed out or "not dark blue" — the reactor is fine, the rest isn't** | `MK 42-18` (and only this build): the measured teal ladder had been applied to the reactor alone, and the rest of the panel — state lamps, `CYAN` numbers, log text, clock — was still on rungs that are **brighter than the brightest pixel in a hologram**. Every ink the eye reads is on the one ladder now and `SPEAKING` tops out at `#94d8f8`; if your panel has `#ace6ff` or `#d9f3ff` letters, you are running `MK 42-17` or older. Stop, then Run (F5) and read the FIRST SYSTEM line — it must say `(build MK 42-18)`. To change the character of the ball itself rather than the panel, ⚙ SETTINGS → **REACTOR CORE** (how pale the middle is) and **REACTOR STYLE** (`CORE` centre-lit / `SHELL` edge-lit) both preview the instant you click and save only on APPLY. §7.49 |
| **He greets you out loud and then NOTHING moves — no log lines, the reactor frozen, typing dead** | `MK 42-16`: the panel had one heartbeat and it died on its own paint. The reactor's name was drawn with `-outline`, which canvas **text** does not have, so every frame raised `TclError` and the loop mistook that for "the window closed" and stopped re-arming — the voice kept talking because it is a different thread. Fixed by `_halo_text()` plus a `finally:` re-arm and a `_still_alive()` exit test. **From this build he writes the answer for you: `jarvis-launch-diag.txt` appears beside `jarvis.py` the moment his screen stalls 3 s after the greeting, and it names the line of code he stopped on.** Also check ⚙ SETTINGS → the live **"Panel heartbeat"** line: a fraction of a second means he is breathing; a number counting up while the window sits still is the freeze, proven. Older `jarvis.py` in memory? Stop, then Run (F5) and read the first SYSTEM line — it must say `(build MK 42-16)`. §7.47 |
| `No module named 'pyttsx3'` / `'speech_recognition'` in log | Thonny is using its bundled Python. Read the pip command JARVIS prints at boot (it includes the exact interpreter path) or use Tools → Manage packages |
| Window opens small / in a corner | Fixed: grid weights + DPI awareness + size re-apply after map. If it ever happens again, press F11 twice |
| HUD elements overlap | Fixed: layout scales with window size |
| "Microphone unavailable" | Mic privacy settings, or mic unplugged. With zero packages JARVIS now uses Windows offline dictation, so this should only appear if Windows has no speech recognizer at all |
| Voice input never triggers | Wake word mode is ON: start sentences with "Jarvis", or set `"use_wake_word": false` |
| "Speech service unreachable" | Google STT needs internet; typed commands still work |
| No sound at all | Check Windows volume mixer for Python/PowerShell; the System.Speech fallback needs Windows speech voices (Settings → Time & language → Speech) |
| Boot log shows edge-tts/System.Speech instead of Piper | `piper.exe` or the `.onnx` + `.onnx.json` pair was not found: check `"piper_dir"` (default `C:\piper`) contains `piper.exe` and the file named in `"piper_model"` |
| AI replies error 401/404 | Wrong API key or model name in config.json. Build `2026-10-03.r5` runs an **AI brain self-test** at boot and prints the exact server verdict, e.g. `AI brain self-test failed: HTTP 404 (Not Found). <Google's message>`. Whitespace in `ai_model`/`ai_base_url` is now stripped automatically (a stray space was silently causing 404s). The detail also appears in the log as `AI brain error 404 …` |
| `Speech API error 503 (Service Unavailable)` | Gemini free tier momentarily overloaded — JARVIS already retried and tried backup models; speak again or wait a minute |
| Same error repeats every few seconds | Room noise was tripping the mic gate. Build `2026-10-03.r5` drops noise bursts shorter than 0.35 s, ignores wake-word-less chatter when the brain is online, and rests the mic 30 s after 3 consecutive cloud failures. Check the boot log's `(build …)` stamp to confirm you run the newest jarvis.py |
| JARVIS keeps working when the brain is down | By design: on a brain failure JARVIS says **once** "My online brain is unreachable right now, so I am using my built-in skills instead", then answers from Wikipedia / built-in skills. It never speaks raw error codes aloud — details go to the log only |
| 404 "no longer available to new users" | Google retired that model for freshly created accounts (gemini-1.5 / 2.0 / 2.5-flash as of Oct 2026). Build `2026-10-04.r6` defaults to `gemini-flash-lite-latest` for speech and `gemini-flash-latest` for chat, and falls through a list of live models automatically |
| Replies sound canned / boot log says `No AI API key` | The brain had no key: paste your Gemini key into `stt_api_key` (it now powers the brain too) or set `ai_api_key`. See section 6 |
| He answers in writing when I expect speech | Silent mode is on (the HUD shows `SILENT` and the `VOICE:` button reads `VOICE: SILENT`). Say "speak again". It is remembered in `config.json` → `"silent_mode"`, so it survives restarts by design |
| **A simple sum takes twenty seconds, or comes back wrong** | `MK 42-8`: arithmetic is a built-in skill now — `math_answer()` works it out on this machine in about **0.3 ms** and never asks the internet, and the AI brain only sees the sentences that are not sums. If a sum still sounds slow, read the log line: it names each model the cascade hopped through and how long it waited. Wrong on rounding? `round 2.675 to 2 decimal places` answers **2.68** (a 5 goes up, as a teacher marks it); Python's own `round` would have said 2.67. §7.42 |
| **JARVIS is slow on anything that needs the brain** | `MK 42-8`: one deadline per question (`ai_deadline`, default 30 s) instead of a walk that could take minutes, one attempt per model with no sleeps, a model that just failed skipped for two minutes, and the model that last answered remembered in `ai_last_good_model`. **⚙ SETTINGS** has the one knob (**"Seconds I wait for my online brain"**), the read-out **"Last answer: \<model\> in N.Ns (M attempt(s))"** and the **TEST MY BRAIN NOW** button that tells you which model replies and in how long. §7.42 |
| "There is no picture on the clipboard" | Whatever you copied was text, not pixels. Press Print Screen, or use a viewer/browser "Copy image", or select an image **file** in Explorer and Ctrl+C it. Then Ctrl+Shift+V. `IMG: -` in the HUD means nothing is attached |
| He says the picture needs the AI brain | Vision requires a key (section 6, option B) on a vision-capable model such as `gemini-flash-latest`. Wikipedia/built-in answers cannot look at pixels |
| Saying "show me the hologram" brings the communication log back instead | `MK 41-1`: "hologram" literally contains the letters "log", so the log command was hijacking it. Now matched as a whole word. Restart (Stop + Run) into `MK 41-1` |
| Preview the hologram does nothing / no picture appears | `MK 41-2`: the first paint centred on the canvas's *mapped* width, which is `1` until Tk realizes the window — on a busy machine that never caught up, so the picture drew off-canvas. It now centres on the configured size and forces a realize. Restart into `MK 41-2` |
| JARVIS kicks me out of another app *sometimes* | `MK 41-3`: a finished timer/alarm/reminder raised the panel and grabbed the keyboard. A due timer now brings the panel back quietly without taking focus. If it still happens, note whether it lines up with a reminder going off |
| Hologram preview shows nothing and I don't know why | `MK 41-3`: the Preview button now prints a verdict naming the cause — off / no PNGs / window not created / undecodable / `NOT mapped` / `see-through unsupported`. Read that line |
| The preview verdict says **"the hologram window could not be created"** | `MK 42`: that was a real Tk error being swallowed. The window bound `<Button-1-Press>`, which is not a valid Tk pattern (*"extra characters after detail in binding"*), so `_open_win()` raised every single time and **no hologram window had ever existed since `r40`**. Now bound with `<ButtonPress-1>` / `<B1-Motion>` / `<ButtonRelease-1>` on the canvas, and the exact error text is kept in the verdict if it ever fails again. Restart (Stop + Run in Thonny) into `MK 42` and press **Preview the hologram** — the verdict should now read *"shown …: window mapped WxH at +X+Y, see-through on, N step(s) x 16 angle(s), spin 90 deg/s"*. Full story in §7.33 |
| The hologram's deck is an empty black void, or the live numbers print inside the machine | `MK 49` drew the keyboard back onto the deck (five rows of caps, spacebar, trackpad) and moved the numbers onto a framed HUD plate in a strip under the projection - see-through on the machines, slate on hand/head/voice - and closed the plexus lattice from 30 to 22 px, which is what "budget" actually was. If his pictures still show an empty deck, his `hologram\` folder is an older bake: `MK 49` frames are 54-126 KB each, the folder totals 40.9 MB, and its `anchor.json` carries a `"plate"` key. Copy the whole folder over and press F5 in Thonny. §7.41 |
| The hologram has no projector beam, no floating HUD panels and no corner brackets | `MK 48` bakes the Iron Man stage into all 368 pictures: a cone and lamp under the free-standing subjects (who now float clear of the pad), telemetry pins with line icons at the frame edges, two schematic panels and corner brackets with a top tick ruler. If his pictures show a bare model on a bare pad, his `hologram\` folder is an older bake — `MK 48` frames are 40-85 KB each and the folder totals 28.3 MB. Copy the whole folder over, `anchor.json` included, and press F5 in Thonny. §7.40 |
| The hologram looks like a **solid** low-poly model, not the net of glowing lines he asked for | `MK 47` restyled every one of the 368 pictures: no fills at all, a jittered plexus lattice per face, a bead at every crossing, depth in alpha only, the lid's screen left open, and a dark-teal glow plus dust behind the object. If his pictures still show panels, his `hologram\` folder is an older bake — `MK 47` frames are 40-85 KB each and the folder totals 27.6 MB. Copy the whole folder over, `anchor.json` included, and press F5 in Thonny. §7.39 |
| The hologram's live numbers are hard to read, or sit on top of the drawing | `MK 46`: the `MK 43` readout prints downward from the anchor in `anchor.json`, and until now the floating part (the keyboard, the speaker, the disc) hung across the same spot — harmless while the art was thin wire on black, unreadable once `MK 46` filled the panels and beaded every corner. The parts now float in the **upper** half of the cutaway and no vertex bead is drawn inside the text band, so the numbers print on clean see-through black (machines) or on the navy telemetry slate (hand, brain, voice). If you are still seeing text over the model, your `hologram\` folder is an older bake: it has **320** PNGs, `MK 46` has **368**. Copy the whole folder over, `anchor.json` included. §7.38 |
| **He answers "what are the holograms you have" with "I did not recognize that command"** | `MK 45-1`: that question used to be handed to the AI brain, so a timeout left him saying he did not know about pictures sitting on his own disk. It is a built-in skill now, answered by listing the `hologram\` folder itself — the real machine count, picture count, angles and the exact words that work — and it runs whether the brain is up or down. If he says the folder is empty, he is telling the truth: the PNGs did not come along. §7.37 |
| The hologram appears but I want to **turn it**, or it looks steppy | `MK 42`: the art is now baked at **16 angles** (`cpu.png` + `cpu_r01…r15.png`), and it spins on its own at `hologram_spin` degrees a second. **Drag left/right across the hologram** to turn it yourself; **stop dragging and it keeps turning from wherever you left it**; a plain click still puts it away. Adjust or freeze it with **⚙ SETTINGS → Hologram → Spin speed** (`0` = still) or by voice: *"rotate the hologram"*, *"turn the hologram to the left"*, *"spin the hologram faster"*, *"stop the hologram spinning"*. If a concept only has its unbaked PNG (an old `hologram\` folder), it still shows — it just cannot turn. §7.33 |
| **The camera is tanking the fps** — SETTINGS is slow, and boot measures a good frame rate that then collapses | `MK 42`: both are the camera, and it now stops costing anything when you are not using it. (1) Hand tracking opens **4 s after the boot greeting** instead of during it (`hand_start_delay_s`; `0` = the old eager start), which is why the measured rate used to fall right after *"systems online"*. (2) **SETTINGS or a hologram puts both camera threads to sleep** (`hand_pause_ui`, a checkbox in SETTINGS) and wakes them when that window closes — which is what makes SETTINGS as quick to open as the pre-camera build on the USB stick. (3) A resume is re-synced quietly, so a pause never trips the `r31` *"camera froze"* report. `hud_calm_fps` is **still 12** — raising it three times in `r38`/`r40`/`r41` regressed this machine, so no HUD repaints were added here. §7.33 **`MK 45` found the remaining half**: the camera was being *told* to send 30 frames a second while the hand model only looked 20 times (and mostly far less), so most of what arrived was read, converted and thrown away. It now asks for `hand_detect_fps × 1.5` (**18**, floored at 8, capped at 30), the look default dropped **20 → 12** in all three `config.json` copies, and there is a **"Camera frames I ask for"** knob (0 = follow my model rate) that reopens the camera on APPLY. Read it back in the health line — `delivers 18 fps, asked 18, dot gets 12 fps` — or press **Why is the dot slow?**, which now names the waste and the exact knob to change. §7.36 |
| **I say "minimise JARVIS" and he throws me out of the app** | `MK 44` did exactly that: it shrank the *window* into a 470 px panel in a corner of the *screen*, which is not what he was asked for and is now deleted. In `MK 45` a minimise changes **only where the reactor is drawn** — same fullscreen panel, same grid, same SYSTEM STATUS block, same clock, same log, and the moving circle shrinks into a corner *of that panel*. Nothing is hidden, folded away or moved, so there is no window state left to fight over. Press the dash again or say *"come back"* for the big circle in the middle. Pick the corner and the circle's width in **⚙ SETTINGS → MINIMISED REACTOR**, whose status line tells you which corner it will use. Say *"minimise jarvis"*, *"make the circle small"* or *«μίκρυνε τον κύκλο»*. §7.36 |
| **The hologram is a small picture sitting on top of JARVIS** | `MK 43`: two causes, both fixed. (1) The size was clamped to 620 px and then shrunk by `subsample()`, which throws pixels away — it now targets the whole screen (`sw-56 × sh-110`) and the usual path is **no resampling at all**, so the machine is drawn at its real 1094 px (zoomed 2× on a 4K panel). (2) His own fullscreen panel was behind it, so the two read as one image — the hologram now **takes the panel out of the way** and brings it back quietly when the hologram goes away. §7.34 *(How* it gets out of the way changed twice: `MK 44` shrank the window into a corner of the screen and was rejected, and `MK 45` leaves the window alone and shrinks only the reactor into a corner of the panel — see §7.36 and the row above. Because that is the same minimise he can do himself, a hologram that finishes will **not** undo a circle you had already put in the corner.)* |
| The hologram shows no numbers in the transparent part | `MK 43`: the live readout is painted from `anchor.json` beside the pictures, which records each concept's **cutaway centre at all 16 angles**. So the folder needs `anchor.json` (an `MK 41`/`MK 42` art folder does not have one) — copy the whole `hologram\` folder from this build. A concept whose numbers Windows cannot give paints *no* lines rather than a zero, and the Preview verdict / status line says which folder and how many pictures it found. §7.34 |
| **"what resolution is my screen"** took a screenshot instead of answering | `MK 43`: `"my screen"` is also a capture trigger, so the screenshot flow intercepted it before the hardware readout could answer. A question about the screen's own numbers (`resolution`, `dpi`, `refresh rate`, `how many pixels`, `monitor size`) now stands down from capture, and *"look at my screen"* / *"take a screenshot"* still work exactly as before. §7.34 |
| The hologram disappears before I have read it | `MK 43`: `hologram_seconds` defaults to **14 s** (was 6). Check `config.json`: a file written by an older build still says `"hologram_seconds": 6.0` and `"hologram_fps": 8`, and a saved value always wins over the default — this build migrated both in all three copies. §7.34 |
| The hologram freezes or stutters while I drag it | `MK 43`: a screen-sized PNG costs 20–25 ms to decode on this machine and `MK 42` decoded all 16 angles of every step up front. Angles are now decoded **on demand** (one per heading, cached, with a 30 ms ceiling so a fast drag cannot queue a flood). It costs at most one decode per quarter turn; a hologram watched from the front decodes exactly one picture. §7.34 |
| **The middle of the panel is a dial with tick marks, or he still glows green while listening** | That is `MK 43`, not `MK 43-1`. `MK 43-1` replaced the dial (three rings, five dashed arcs, 36 ticks) with `_reactor_sphere()` — the video's ball of light in the renderer's own blues — and moved the last green out of `STATE_COLORS`. Thonny keeps running the file it loaded, so **Stop, then Run (F5)** and read the first SYSTEM line, which must say `(build MK 43-1)`; the boot line itself still says *"MK 43 fully operational"*, because a patch does not move the generation number. §7.44 |
| **The reactor is a circle of a few thin rings and it barely turns — "a still blue circle"** | That is `MK 43-1`, which was drawn from a memory of the video. `MK 43-2` measured the recording instead: the outer arcs run at the measured ~125 deg/s (it turned at ~13), the globe is a projected depth-split net of ~440 chord segments rather than a dozen curves, the arcs outside it are solid and thick at 1.2–1.5 R, and the hot core is a tenth of the ball across instead of a blue disc. It is 82 items per motion frame against the dial's 96, so it is denser *and* still under the old ceiling, and `hud_calm_fps` is still 12. **Stop, then Run (F5)** and the first SYSTEM line must read `(build MK 43-2)`. §7.45 |
| **The panel is still amber / yellow-orange** | `MK 43` took the accent from the hologram renderer itself — `AZURE #68cafa` (`CORE`), `AZURE_DEEP #3496d0` (`MID`), `AZURE_BRIGHT #ace6ff` (`NODE`) — and `THINKING` moved off `#ffb020` (since `MK 43-1` `THINKING` is `NODE` itself and the whole state ramp lives inside these three). Four things stay warm on purpose because they are *signals*, not style: the CPU temperature warning, the two-press close confirmation, the red danger lamps and the pinch lamp the hand HUD lights when the camera sees a pinch. If you still see an amber reactor, you are running an older `jarvis.py` in memory: **Stop, then Run (F5)** in Thonny and read the boot line, which should say *"MK 43 fully operational"*. §7.43, §7.44 |
| **The loading screen is stuck / never finishes** | It cannot hang: `BOOT_TIMEOUT` is **45 s**, after which the screen gives up and shows the panel anyway. Whichever row never turned OK is the stage that did not report, and `end_boot()` writes the tally to the log — `Boot screen was up 45.0 s, 8/10 stages reported (7 online, 1 limited, 0 failed). Never reported: MIC, BROWSER.` The ✕ in the top-right corner is never hidden, so you can always close him from that screen. §7.43 |
| **I want the plain start-up back** | **⚙ SETTINGS → Boot loading screen** → untick it and press APPLY (or set `"boot_screen": false` in `config.json`). The status line under the box says exactly what the current settings will do, and the **PREVIEW** button runs the screen in about a second so you can see it before you decide. It changes the *next* start-up, not the window you are looking at. §7.43 |
| The loading screen flashes past and I cannot read it | Raise `"boot_screen_ms"` (0…400, default **90** ms per stage). It is a floor, not a wait: a machine that genuinely needs longer already spends longer, so this only ever adds visible time on a fast one. On a short window some rows are replaced by a single honest line, `and N more stage(s)` — the panel is fitted to the canvas, not to one screen size. §7.43 |
| He answers with CPU/RAM/temperature when I was only *mentioning* those words | Fixed in build `2026-10-04.r12`: a reading needs an explicit status shape ("cpu usage", "how much memory do I have", "how hot is my cpu"), and naming the machine is only enough when the sentence also carries a measurement. So concept talk ("what is a cpu", "temperature of the sun", "how much memory does that game require") and compliments about *him* ("I think your memory is fascinating", "your memory is better than mine") go to the brain. See section 7.3 |
| His RAM total is not the size on my box | He quotes what Windows can address, in GiB: about 7.7 on an 8 GB machine, about 3.9 on a 4 GB one (Settings → System → About lists the same as "usable"). If he is really wrong on your hardware, `system info` prints the same figure and Task Manager's Memory tab is the tie-breaker — see section 7.3 |
| A timer or alarm never went off | Check `Timers: N running` in the boot log and say "list my timers". Silent mode **mutes the chime by design** — the HUD still flashes. Windows may also be asleep: any item that came due while JARVIS was closed fires the moment he starts, announced as "This came due while I was away" |
| "set a timer for 5" answers "I need a time for that" | A bare number with no unit is ambiguous (5 hours? 5 pm?). Say "5 minutes", "five minutes", "half an hour" |
| Screenshots go missing / "where is the screenshot?" | `SCR:`/Ctrl+Shift+S and "take a screenshot" save to `Pictures\JARVIS` (`screenshot_<stamp>.png`, `_1`/`_2` on a same-second collision). "look at my screen" without a save request is deliberately a temp file that he deletes after answering. Set `"screenshot_dir"` in config.json for another folder |
| "I could not capture the screen" | Screen capture is Windows-only and needs an unlocked session (a locked or switched-user session returns black or nothing). Ctrl+Shift+S does the same thing from the HUD |
| Console says "locked after too many wrong PINs" | Three wrong PINs start a 3-minute timer; the wait is counted down in the message. Nothing else is affected — ask him the time as usual meanwhile |
| Forgotten the super-user PIN | Close JARVIS and delete `jarvis_admin.json` next to `jarvis.py`. The PIN and the profile list are rebuilt on next boot; every `jarvis_memory_*.json` file (all the facts and conversations) is untouched |
| "I did not recognise that profile" | Two profiles whose labels share a word are ambiguous: pick the number from the list instead of the name |
| He speaks in the old robotic Windows voice on *another* computer | That machine has no `C:\piper`, so the chain dropped to System.Speech. Run him from the `JARVISBUND\` folder (section 7.9), which carries its own `piper\` voice, or copy the Piper folder to that PC |
| Greek text is read aloud as gibberish / in an English accent | Greek needs a **Greek voice**. The bundled Piper model is English, so JARVIS skips Piper for Greek and falls through to edge-tts (`el-GR-NervosNeural`), then pyttsx3/System.Speech. For offline Greek, install the **Greek** Windows language pack (Settings → Time & language → Language & region → add Ελληνικά → Speech) so System.Speech has a Greek voice, or drop a Greek Piper `.onnx` (name containing `el_gr`) into `piper\`. edge-tts Greek needs internet |
| Offline dictation doesn't understand Greek | The Windows offline recogniser must have the **Greek (el-GR)** speech feature installed, and the language must be set to `el` (or auto with Greek speech). Cloud STT (section 5) is far more accurate for Greek and needs no language pack — paste a free Gemini/Groq key |
| He still pauses 2–3 s before speaking a long answer | Update to build `2026-10-05.r15` (section 7.11): sentence streaming + boot warm-up start audio after the first sentence. If the boot log shows **System.Speech** instead of Piper, you are on the fallback voice (no `piper\`) — see the row above |
| "Hand tracking needs 'mediapipe' and 'opencv-python'" / "no camera" | Run the pip command JARVIS prints at boot **in that same interpreter** (the line shows the exact `python.exe` path — Thonny's bundled Python is a different one, and installing into the wrong Python is the usual reason a feature still says it is missing after you "installed it"). Check `hand_landmarker.task` sits next to `jarvis.py`, and that another app isn't holding your webcam. Nothing else breaks if you skip it — leave `hand_tracking` off |
| The blue dot is there but clicks land on nothing / the wrong place | The dot is an overlay, so a pinch has to reach whatever is **under** it — not the dot, and not JARVIS's own panel. Press **⚙ SETTINGS → Hand tracking → Watch one pinch (tell me what happened)** and pinch once: he answers with the camera's reading, whether a click left, and the window that received it (§7.14). `nothing` or a JARVIS window in that answer means the fullscreen HUD was in the way — tick **Let my gestures click through my panel** and APPLY, which takes effect immediately. Raise **Pointer speed** if the dot lags your hand, or un-tick **Mirror my movements** if it feels reversed. Hand tracking is Windows-only |
| No dot at all when hand tracking is on | First: ⚙ SETTINGS → Hand tracking → **Show the dot (self-test)**. It draws the dot at the centre of your screen for 3 s without needing a hand, so it separates "the overlay cannot be drawn" from "the camera does not see me". If the self-test shows nothing, the log line tells you the overlay flags (`ok 0x…`, `rejected on 0x…` or `error …`) — that is a drawing problem, not a camera one. If the self-test works but your hand does not: the status line shows "last hand seen …", the camera index can be changed and **scan** lists the webcams JARVIS can really open, and the dot is deliberately hidden while no hand is in frame unless you tick **Keep the dot on screen**. Build `2026-10-05.r20` is the one that actually fixed "I don't see the dot": the overlay was being marked click-through **before Tk had ever painted it**, which leaves a layered window with no colour key — and a layered window without one draws *nothing*, so the dot was there, sized, positioned and invisible. It is now mapped, painted, and only then styled (verified by reading real pixels off the screen). `r19` had already fixed a related bug that made the window 1×1 px: a borderless Tk window needs its size as well as its position. `hand_dot_size`, `hand_dot_color` and `hand_camera` live in `config.json` |
| The Settings panel is taller than my screen | Fixed in `2026-10-05.r20`: the panel's body is now a scrolling area capped to about 72 % of the screen height, with the title and the APPLY / TEST VOICE / CLOSE buttons pinned outside it, so the window always fits and every control is reachable with the mouse wheel or the scrollbar |
| Pinch grabs a window instead of clicking (or closing my fist fires a stray click) | Update to build `2026-10-06.r23`, where a **grab has to prove itself**: the free fingers must be folded into the palm (the `fold` number in the status line has to fall *under* `shut`), and a pose that matches both readings goes to the **click**. Then press **⚙ SETTINGS → Hand tracking → Measure my hand (fix pinch)**: hold an open palm, then a pinch, then a fist, three seconds each, and he puts every gate — reach, straightness, fingertip gap and fold — in the gap between *your* pinch and *your* fist, and picks which side wins from your own hand. He prints what he measured (`measured - open palm reaches 1.45 / pinch: meet 1.21, touch 0.12, index 0.88, fold 0.90 / fist: meet 0.63, index 0.38, fold 0.36`) — read that line before touching any threshold, it says which gates moved. The dot turning **orange** while you pinch proves the camera sees the gesture; if it turns orange and still grabs, the line is wrong, not the camera. If your hand simply cannot pinch without looking closed, un-tick **A closed fist may grab and move a JARVIS window** and grabbing is gone (the dot and the pinch-click keep working); tick **Fist wins over the click** to put grabbing first again. A gesture still has to be **held** about a sixth of a second, which is why the flicker on the way into a fist does not fire a click; nothing fires at all while he is measuring. The pinky is never counted, and grabbing deliberately does nothing unless the dot is over one of JARVIS's own windows |
| The first pinch does nothing and only the second or third one clicks | Fixed in `2026-10-06.r24`. The hold used to restart whenever MediaPipe dropped the pose for a frame — which it does constantly — so a single pinch rarely accumulated enough consecutive frames to pass. A pinch is now an **episode**: the clock runs across gaps shorter than 0.2 s and a hand that briefly leaves the frame gets a second of grace, while a deliberate open palm or fist still cancels it (so the flicker on the way into a fist cannot click). If you want the click the instant he sees it, pull **⚙ SETTINGS → Hand tracking → Pinch hold time** down to 0 ms; if it now clicks too eagerly, push it up toward 400 ms. The **Live status line** tells you which half is failing: `pose: pinch` means the camera saw it, and `speed:` tells you how many frames a second he is really getting |
| The dot does not move for the first seconds, or freezes and then jumps across the screen (`r31`) | Read the **camera health line** in ⚙ SETTINGS → Hand tracking (`camera: following your hand | stream 29 fps, detect 21 fps (DirectShow)` / `freezes 2 (last 4.2s), echoes 118, reopens 1`) — those counters say whether your webcam stopped delivering frames, which is what a frozen-then-teleporting dot always was. Since `r31` JARVIS notices by itself: a read blocked over `hand_stall_reopen_s` (3 s) reopens the camera, the 0.6 s of queued frames after a freeze is dropped, and no single tick may move the dot more than `hand_max_step_px` (**px per tick (burst brake)**, 260 default). Then press **Test the dot (watch it 6s)** and wave an open palm: it names the shape (no hand reached the camera / stuck stream, reopened N times / stream healthy so wave bigger / tracking live). The dot is a **hollow grey ring** until the camera has really seen a hand and turns **solid blue** the instant it does, so a grey ring means "not yet", not "broken". Hand tracking also opens the camera first at boot now, instead of after the voice warm-up (§7.18) |
| The dot still lags, feels heavy, or stops mid-gesture (`r32`) | Press **⚙ SETTINGS → Hand tracking → Why is the dot slow?** — it reads the two threads apart and names the one stage that is costing you: `the camera only gives 8 fps` (a dim room stretches the shutter; **Force a fast shutter** and APPLY), `the detector is the bottleneck` (give the CPU a rest), `frames arrive on time but sit around 140 ms` (buffering — restart hand tracking), `the stream froze N time(s) and echoed M frame(s)` (the driver, not the gesture code), or `that is a smooth pointer - the 'Reach ahead' and 'Pointer glide' sliders are what to move, not the camera`. `r32` also rebuilt the path around this: capture and MediaPipe run on **separate threads** (13.5 → 28.1 samples a second measured on the same camera and model), a stale frame is thrown away instead of drawn (`hand_stale_drop_ms`), the camera's exposure and size are chosen by **measurement** at open, and smoothing is by **time** rather than by frame so it feels the same at 7 fps and 30 fps. If the dot died while your hand was **holding still**: that was `r31` mistaking an unmoving room for a stuck camera and reopening it every two seconds — `r32` only reopens on a read that returns without waiting (`echoes`), and a still picture now still reaches the dot (§7.19) |
| The pictures are ready on time but the pointer still feels heavy (`r33`, reframed by `r35`) | That was JARVIS's own HUD, not the camera and not the tick period. The dot shares the UI thread with the HUD canvas, and one `_draw_hud` deletes and re-creates about **214** canvas items; measured inside a real app with the real camera, that paint was long enough that the dot's window moved only **18 times a second (tick 31.6 ms median, 66.7 ms worst)** even when the HUD was throttled to 12 frames a second — worse than r32, which is why "less often" alone was not the cure. `r33` fixed it by drawing the panel **plainly while tracking** (`_hud_calm`: no grid, one ring, 12 tick marks — **37 items instead of 214**), and the dot went back to **32 moves a second**. **`r35` removed that cheap canvas** because the user called it the "budget version" and did not want his real panel switching into it: there is now a single full-quality `_draw_hud`, and the same starvation is avoided by **repainting it less often** (`hud_calm_fps`, and half/quarter again under the r34 yield) rather than by drawing fewer things. The dot's own wins from r33 all stand and are unchanged: a **16 ms** tick with its heavy duties time-gated off it, skipping any `geometry()` call that would not have moved the dot, and aiming by the **measured** age of the picture with `hand_predict_ms` (140) as a ceiling instead of a guess. Read it back in **Why is the dot slow?** — the report keeps the two counts apart (`the dot's window moved 32 times a second; my tick ran 59 …`). If the pointer feels coarse **while hand tracking is on**, lower **HUD while tracking** (`hud_calm_fps`) to 2-6 and APPLY, or **Pointer refresh** to 8 ms — the decoration slows, the hand does not. Three things were measured and deliberately *not* done: 60 fps capture (this webcam really delivers 31.17 fps even when the property reads back 60), smaller pictures for MediaPipe (240/320/480 px all within 1 ms of each other), and a Windows timer-resolution change (`timeBeginPeriod(1)` bought nothing here). Note the health line was renamed: `picture at the detector`, not "under the dot", because that is where it is timed (§7.20) |
| Windows move or drag themselves while hand tracking is on (`r31`) | That was a fist misread inside a frame burst grabbing a window and yanking it by the same jump the dot made. Two brakes now: a fist must be held `hand_fist_hold_ms` (**ms before a fist may grab**, 400 ms default) before it may take hold of anything, and the drag itself is clamped to one step per tick, so even a bad reading moves a window a little instead of across the screen. Set the knob to 0 for the old instant grab, or un-tick **A closed fist may grab and move a JARVIS window** to switch grabbing off entirely (the dot and the pinch-click keep working) |
| The dot trails my hand by a noticeable fraction of a second | `r24` rebuilt the capture path: the webcam opens through **DirectShow** with MJPG at 30 fps and a one-frame buffer (Media Foundation queues several frames ahead of the model, which is what the lag was), the frame is shrunk to 320 px before MediaPipe sees it, and a fixed 8 ms sleep per loop is gone. Read **⚙ SETTINGS → Hand tracking → Live status line**: `speed: 29 fps detected through DirectShow` is healthy; if it says detection is the bottleneck, lower nothing and give the CPU a rest (close the browser preview, or move to a lighter page). **Pointer speed** is the separate knob for how *far* the dot travels, not how fast |
| Two fingers up does nothing / scrolls the wrong way | The pose is index + middle raised with the **ring** folded, and the page that scrolls is the one **under the dot** — the dot deliberately holds still while you wave. Check the dot turns **green**, which proves the camera saw the pose. Since `r25` the pinky and thumb are ignored in that reading, so holding your hand sideways (which used to lift the ring and cancel every wave) no longer breaks it. If the dot is over his browsing window the wave goes to the real page through Chrome's debugging port; otherwise the wheel is posted straight at the window under the dot (§7.14) — the status line says which: `last wave went to: Chrome page moved 120 px`, `... scrolled by message`, `... nothing under the dot took the wheel`. Un-ticking **Two fingers up + a hand wave scrolls the page** makes the pose inert and the log says so once. A wave cannot click and cannot grab |
| My pinch is clicking JARVIS's own panel / my HUD is in the way all the time | Fixed in `2026-10-06.r25`: in fullscreen the HUD covered every pixel, so it was the window under every dot and it took every click and every wheel notch. **⚙ SETTINGS → Hand tracking → Let my gestures click through my panel** (on by default) marks the panel `WS_EX_TRANSPARENT` + layered so Windows still paints it but hit-testing skips it; APPLY does it live and **Watch one pinch** confirms it. Say *"click through off"* / *"out of the way"* to put it back when you want gestures to hit his own buttons. If the status line reads `panel click-through: rejected on 0x…` or `error …`, Windows refused the style — say *"out of the way"* again after toggling fullscreen, since Tk restores window styles when it re-maps |
| Clicking his typing box opens the taskbar / a random app instead of typing (`r25`, fixed in `r26`) | That was `r25`'s own damage: `WS_EX_TRANSPARENT` does not know a hand from a mouse, so the panel that let the pinch through let the *mouse* through too, and a click on the entry pressed whatever sat behind it. Since `r26` the panel is only out of the way **away from his own controls** — the bottom bar, the top-right window buttons and the log column stay solid, decided from where the pointer is, twelve times a second, and re-checked at the exact spot a pinch or a wave fires. So the mouse can always reach the typing box, and a pinch aimed at the canvas still goes through to the window behind. If a click lands on him when you meant the desktop, the status line says so (`last pinch went to: my own panel - where the pointer sits it stays clickable on purpose`) — move the dot off his bars. **Ctrl+Shift+C**, or saying *"click through off"*, makes the whole panel take its clicks back instantly if you want the mouse to own the screen |
| His browsing window is in the way / too small / I closed it by mistake | It is a real window now (`r25`): drag its **≡ ◉ JARVIS is browsing** bar (mouse or a closed fist), press **⤢** to change size, **✕** to put it away — and it comes back where you left it. Say *"move the browsing window to the top left"*, *"make the browsing window bigger"*, *"close the browsing window"*, *"show the browsing window"*, or use **⚙ SETTINGS → Browser control → Preview size / Window spot**. Closing the picture never stops the browsing: his Chrome keeps working, only the preview goes away |
| The hand bar is in the way | It only exists while hand tracking is on. Press **HIDE BAR** on it with a pinch, un-tick **Show the big-button hand bar** in ⚙ SETTINGS to lose it permanently, or hold a **fist** on the strip and drag it somewhere else |
| He hears me but ignores me, or keeps asking me to repeat | The offline recognizer rates quiet speech around 0.4 and used to discard anything under 0.5 without telling you, which looked like a dead microphone. Since `r24` the gate is **⚙ SETTINGS → Confidence I need** (default 0.35), and a phrase is always acted on when the fixed command grammar matched it or when it contains your wake word or a command verb in English or Greek. When something really is dropped, the log prints the words, the score and the gate — lower the slider toward *hear everything* if he keeps missing you, raise it toward *only clear speech* if the TV starts giving him orders |
| "open youtube" launches your normal browser instead of JARVIS's | Browser control is off (the default). Turn on **⚙ SETTINGS → Browser control → "Let JARVIS browse the web for me"** and press APPLY, or say "browse for me". Also needs Chrome + `pip install websocket-client`. Since build `2026-10-05.r19` he no longer fails quietly: if control is on and his Chrome still could not take the command, the reply ends with *"My own browser could not do it (reason), so I used your normal one."* — read that reason. Typical: a Chrome window already holding the `jarvis_chrome` profile (close **every** Chrome window and say it again), `websocket-client` installed into a different Python, or Chrome not found where he looks (`chrome_path` names it). Since `r24` a command said right after you tick the box waits up to six seconds for his Chrome to come up instead of falling back instantly, and the profile opens on a real page (`chrome_start_url`) rather than `about:blank` |
| His live browsing preview stays black | Fixed in `2026-10-05.r19`: the preview now asks Chrome to *re-paint* the page for each frame (`fromSurface=false`) and his Chrome starts with the anti-occlusion flags, so a window hidden behind JARVIS's fullscreen HUD keeps drawing. If it is still black, the amber line under the picture and **⚙ SETTINGS → Browser control** status line (`connected on port … - N screenshots, M failed`, or the reason) say exactly what is wrong — press **Test the browser now** to watch him connect from scratch |
| He opens his Chrome on google but never searches for the thing I said | Two causes, both fixed in `2026-10-06.r27`. **The words**: only exact phrases like "and search for" were understood, so "open google and *look up* cats" opened the homepage and he still said he was searching — `site_and_topic()` now reads any wording that names a site plus a topic (see §7.14). **The tab**: JARVIS drives one Chrome page target, and with a second window or a restored session that was not the tab on screen, so the search happened out of sight — he now raises the tab he drove after every jump and re-selects the one he was already driving. To see which one it is on your machine, press **⚙ SETTINGS → Browser control → Try a real search (no talking)**: he opens a search of his own and prints the address the driven tab reports and every tab he can see. The status line under it says `that tab reports: …`, and the log prints `Browser: …` after each jump |
| JARVIS "closes" when his Chrome opens — he is not on the taskbar and only a restart brings him back (`r27` and earlier, fixed in `r28`) | He never closed: the HUD is a borderless window, and Windows gives borderless windows **no taskbar button and no Alt+Tab entry**, so once his Chrome took the foreground there was nothing left to raise him — and restarting opened Chrome again, which is the loop. Since `2026-10-07.r28` he forces `WS_EX_APPWINDOW` on his own top-level (clearing the tool-window bit) and re-asserts it every few seconds and on every restore, so **his button is on the taskbar** — click it. If he is covered right now, say **"come back"** («έλα πίσω», also *"show yourself"*, *"where did you go"*, *"I can't see you"*): listening does not need window focus, so voice still reaches him, and he lifts his panel above the other window and prints `my panel: on the taskbar - click it if a window covers me` — or, if Windows refused the style, that refusal instead of a lie. His Chrome also no longer opens at boot: browser control **arms** (`armed - my Chrome opens the first time you ask me to browse`) and the window appears only at a browse command or **Test the browser now**, when he raises himself back into view. Full story in §7.15 |
| The moment I click on JARVIS he closes / he disappears when I click him (`r29`) | Three different things wore that one symptom, and all three are fixed in `2026-10-07.r29`. (1) **The cross and `Escape` quit on a single press** while `r26` deliberately keeps the top-right corner clickable — they now need **two presses inside six seconds**, and the first says so. (`r30` then took `Escape` away as a quit key altogether, because a fullscreen panel that holds the focus receives every `Escape` you press for anything else — see the next row.) (2) **His own taskbar button minimises him**, and a borderless window has no title bar to click back, so an accidental hide looked like a quit: unless he hid himself on purpose he now **brings the panel back by himself** and names the click that did it. Turn that off with **⚙ SETTINGS → "Bring myself back if something hides me"** (or *"let them hide you"*), and prove it works with **Check that a click cannot hide me**, which reports `visibility test: guard works: …`. (3) **A deliberate `—` hide left nothing to click**: he now leaves a **"JARVIS - click"** chip in the bottom-right corner, and click or pinch it restores the panel where it was. Say *"come back"* / «έλα πίσω» if you cannot find either. Full story in §7.16 |
| JARVIS launches and closes all the time, with nothing in the event log and exit code 0 (`r29`, fixed in `r30`) | It was `r29`'s own `Escape` binding. His panel is **fullscreen and takes the keyboard focus**, so every `Escape` pressed for any other reason on the machine — dismissing the Windows dictation bar, backing out of a dialog behind him — arrived at JARVIS as a close request, and two reflex taps ended the session. An exit code of 0 means a *deliberate* `root.destroy()`, not a crash, which is why nothing was logged anywhere. Since `2026-10-07.r30` **`Escape` only cancels**: it clears what you were typing and forgets a close you had armed, and it cannot shut him down. The cross — two presses inside six seconds — is the only keyboard-free quit, and a spoken goodbye needs his name (*"jarvis goodbye"*), so a mis-heard *"bye"* is dropped and logged instead. Every close now writes its own reason first (`closing because: a second press of the cross, 3 seconds after the first`), and he can only say *"Powering down. Goodbye."* once. Want the key back? **⚙ SETTINGS → "Let the Escape key close me (needs two presses)"** (off by default, `"escape_closes"`), or say *"let the escape key close me"* / «το escape να με κλείνει». The status line under it always says which rule is in force. Full story in §7.17 |
| He minimises himself / the panel disappears and I can't get back, and the visibility tick box used to turn itself off (`r29`–`r37`, fixed in `r38`) | The guard undoes an accidental minimise (clicking a borderless window's taskbar button *is* a minimise, with no title bar to click back), but until `r38` it gave up after **six** rapid recoveries and **wrote `hud_stay_visible=false` to `config.json`**, so every later hide stayed lost — exactly the "sometimes it just minimises and I can't reenter". Since `2026-10-18.r38` the guard **never disables itself**: one accidental minimise is undone at once, and a program that keeps grabbing the screen backs off to a calm ~1 retry a second, keeps the corner chip up, and keeps bringing you back. Only your own **dash (—)** button is allowed to keep him hidden now. If a covering window hides even the chip, say *"come back"* / «έλα πίσω» (voice does not need focus). Still want a minimise to *stay* a minimise? Tick **"Bring myself back if something hides me"** off in SETTINGS (or say *"hide guard off"* / *"let them hide you"*) and honouring a hide is then manual-only. The panel's visibility line reads `something keeps minimising me, so I bring myself back about once a second and will not give up …` during a fight. If your `config.json` already had it turned off by an older build, re-tick the box and APPLY (or press RESTORE) once, then `r38` will not turn it off again. Full story in §7.25 |
| The whole panel and the hand dot feel like they repaint in slush, "there are no heavy graphics" (`r38`, retuned in `r39`) | The lag was Tk **item churn**, not pixels: every HUD repaint used to `delete("all")` and rebuild ~220 canvas items, ~70 of them the unmoving background grid and corner brackets, all on the one thread the hand dot shares (the §7.20 finding). Since `2026-10-18.r38` the grid + brackets are a **cached static layer** drawn once per window size and only the moving items are rebuilt each frame, so a repaint recreates far fewer items and the pointer gets the thread back. `r38` also raised the calm rate to `15` fps, but on a busy machine 25% more repaints cost more than the cheaper paint saved, so `2026-10-19.r39` returns it to **`12`** and keeps only the cheap-paint win. Same look, leaner rebuild, never more repaints than you had before. Tune it with **⚙ SETTINGS → Hand tracking → "my panel's frames per second while tracking"** (`hud_calm_fps`, 2–30) — raise it for a livelier panel, lower it to cool the machine. Full story in §7.25 and §7.26 |
| Jarvis keeps taking the keyboard / "kicking me out" while he brings his panel back (`r38`, fixed in `r39`) | `r38` made the visibility guard relentless (about one retry a second during a fight), and every automatic bring-back went through `raise_above()`, which **activates** the fullscreen window and steals the keyboard from whatever you were typing in — the cure for "I can't get back in" became a new "he keeps kicking me out". Since `2026-10-19.r39` the guard recovers **quietly**: it still puts his panel back on screen, then hands the keyboard straight back to the app you were in (`GetForegroundWindow` saved before the raise, restored after), never to his own window. A panel you asked for yourself — the corner **chip**, *"come back"*, a gesture — still raises normally and takes focus, because then you want it. Same `SWP_NOACTIVATE` idea that ended the `r36` taskbar flash. Full story in §7.26 |
| The frame rate is *still* bad even after `r39`, "add more frames" (`r40`) | The per-frame cost was Tk **`create_text`**, not the rings: laying out a font is Tk's slowest canvas op, and the HUD redrew ~25 text items (the four stat bars, the clock, the state word, the badges, his last transmission) on the **same** frame as the cheap geometric motion, every frame. The `r38` grid cache never touched them, and `r39` could not raise the rate without paying for all 25 again. Since `2026-10-19.r40` the panel paints on **two clocks**: the cheap `"dyn"` motion layer redraws at `hud_calm_fps` (**back up to `16`**, because a motion frame no longer drags the text), and the expensive `"txt"` layer redraws only at `hud_text_fps` (default `6`) or **the instant his reply / state / window size changes** (so his answer never looks a beat behind). `_draw_hud` deletes and rebuilds `dyn` and `txt` separately and there is no `delete("all")` left. More frames, less CPU, because each frame is cheaper — not one global rate pushed up and paid for. Knobs: **⚙ SETTINGS → Hand tracking → "my panel's frames per second while tracking"** (`hud_calm_fps`) and **"Text repaint (fps)"** (`hud_text_fps`). Proof: the hand status line now ends `panel: 16 motion + 6 text repaints a second` — compare that number before and after. Full story in §7.27 |
| It is **randomly kicking me out of whatever I'm typing**, and it started when you added the bar up top (`r41`) | The "bar up top" is the **hand bar** (`BE QUIET · MIC OFF · HELP · SETTINGS · HIDE BAR`), and with it the floating pointer dot — both are **separate topmost windows**, not the panel and not the hologram. With **Keep the dot on screen** off, the dot is hidden the moment the camera loses your hand and **re-mapped the instant it returns**, and Tk *activates* a window when it maps it, so every hand you raised stole the keyboard. It only bit people running hand tracking, which is why it looked random. Since `2026-10-19.r41` both windows are marked **`WS_EX_NOACTIVATE`**: they still paint over everything and still take a pinch-click, but they can **never** become the focused window. (Same `NOACTIVATE` idea that ended the `r36` taskbar flash and the `r39` guard steal.) If Windows ever refuses the style, the hand status line says `dot cannot block the keyboard: …` instead of failing silently. `r41` also returns `hud_calm_fps` from `r40`'s `16` to the validated **`12`** — the text-split stays, so motion is still cheaper per frame than `r39`, just not more frames of it on a saturated box. Full story in §7.28 |
| The hologram / "how are my specs running" shows a picture (`r40`) | The `r40` EXPERIMENT: when you ask a specs question (*"how are my specs running"*, *"how's my CPU / RAM / battery / temp / network"*) and the **hologram** is on, JARVIS answers in text and voice as usual **and** floats a glowing wireframe hologram over the machine — a laptop and its parts (CPU die, RAM, cooling fan, battery, drive, network globe), each with its live number, and a general specs question **tours around** it like a 3D model. The pictures are pre-rendered PNGs swapped on a slow timer (a sweep + a bob, no 3D math, no per-frame render), on a borderless topmost window whose black background is keyed out so it looks like it floats. A click/pinch or *"hide hologram"* dismisses it, or it fades after `hologram_seconds` (6). It is **OFF by default** in `jarvis.py` and `JARVISBUND`, so nothing changes until you switch it on: **⚙ SETTINGS → Hologram → "Show a hologram when I ask about my specs"**, with a **"Preview the hologram"** self-test button and a status line naming how many pictures loaded. Or by voice: *"hologram on"* («άναψε το ολόγραμμα»), *"hologram off"*, *"show hologram"*, *"preview hologram"*, *"hide hologram"`. If it is on but the `hologram\` folder is missing, he just answers in text — the art can never blank a real reply. A second bundle, `JARVIS-EXP`, used to ship this switch already **on** with the pictures inside; it was **retired at `MK 85`**, so there is now one bundle to install and the switch lives in `jarvis.py` / `JARVISBUND`. Full story in §7.27 |
| I pressed `—` and he never came back | Since `MK 44` the dash **minimises him into a corner of the screen** — a small panel you can still see, still click, still hear. Press the dash again (the button reads `minimise: puts me in the bottom right of your screen` in his status line), say *"come back"* / «έλα πίσω», or click him: nothing was closed, and the log names the corner he went to. On a build before that he *parked* off-screen and left a small **"JARVIS - click"** chip in the corner instead (it is topmost, so it survives whatever you opened over him) — click or pinch the chip, or say *"come back"*. If neither could be created, the log says `I could not tuck myself away (…)` / `I could not shrink my panel (…)` and he stayed the size he was. Full story in §7.35 |
| Asking about my specs does nothing even with the hologram ON, and **Preview the hologram** says "no pictures to display" (`r40`/`JARVISBUND`, fixed in `MK 41`) | Two separate bugs, both gone. (1) The user runs **`JARVISBUND`**, and its builder never copied the `hologram\` folder, so the feature saw *on* but *no art* and `_holo()` returned `None` — text only, and Preview reported *"there are no pictures to show."* Since `MK 41`, `make_bundle.py` ships `hologram\` into `JARVISBUND` too, and `hologram_dir()` searches **both** next-to-`jarvis.py` **and** the current working directory, so the art is always found. (2) *"how are my specs running"* was deliberately NOT a readout (a *specs* word lives in `_SENSOR_NEVER_RX` so a shopping question never becomes a CPU report) and had **no branch that answered it**, so it fell to the AI with no hologram. Now `hologram_concept(text)` returns `"system"` for specs / *how's my machine* / *diagnostics* / *system status*, and that branch answers with `describe_system()` + the system tour. Full story in §7.29 |
| The hologram only ever appeared for a specs question (`MK 40`, broadened in `MK 41`) | By request it is no longer specs-only. A new `_HOLO_TRIGGERS` / `hologram_concept()` table fires a matching hologram for **CPU, GPU, memory, disk/free-space, network, battery, temperature/cooling, the time and date, weather, and volume/audio**, and keeps the general *"how are my specs running"* as the whole-machine tour. Each is wired into the command branch that already answers it, and `_holo()` still returns `None` when the feature is off or a concept has no picture, so a hologram can never blank a real reply. New `gpu`/`clock`/`weather`/`music` art was rendered with the pure-stdlib generator (`_r40_gen_holo_assets.py`, `ImageGen` was 403). Full story in §7.29 |
| A pinch in his top-right corner closes him / clicks where his buttons are misfire | `r26` keeps that strip solid to the mouse on purpose, so the pinch can press **✕ / — / ⛶**. Since `r29` the cross cannot be fired by accident: the first press only warns and turns amber, and a second press within six seconds is needed to shut him down |
| Panel drags after a long session, or the log is enormous | Fixed in `r29`: the log widget used to grow without limit (a Text widget gets slower with every line in it, and the visibility guard adds lines all day). It now keeps the last 600 lines. If a build before that ever stuttered, restarting JARVIS clears it |
| A pinch is recognised, the dot turns orange, and nothing on screen is clicked | This was the real reason "PLEASE FIX PINCHING" survived six builds: `SendInput` was being handed a 112-byte `INPUT` where 64-bit Windows requires 40, so **every** synthetic click and wheel notch was rejected (`error 87`) while the code reported success. Fixed in `2026-10-06.r27`, and the answer is now on screen: the hand status line ends with `clicks: Windows takes them (40-byte INPUT)` — or the exact refusal. Press **⚙ SETTINGS → Hand tracking → Test the click itself (no camera)** (or say *"test the click"*) to prove the delivery path with no hand and no camera; it moves the cursor onto its own pixel, so nothing is clicked. If it says Windows refused, close any program that owns the mouse (macro/remap tools, some antivirus) or stop running JARVIS as administrator, then press it again |
| UI stutters or the preview stops while he browses | Screenshots come from a worker thread and one DevTools reply can only belong to one caller since `2026-10-05.r19`. "waiting for the last screenshot..." means his Chrome is still busy with a heavy page; the next frame follows as soon as it answers |
| UI slow on old hardware | Raise `33` in `root.after(33, ...)` inside `_animation_loop` |
| The whole UI grinds to a halt, Task Manager shows CPU near 96 % and RAM near 91 % (`r34`) | JARVIS now **yields to your machine**: when he measures it saturated he runs his dot tick and his HUD repaint at half, then a quarter, so your windows keep the core they need. It is automatic and self-clearing (he watches the pressure, dwells 3 s down / 6 s up before he moves the level, and the log line names why: `whole machine is busy — slowing myself down`). The big real cost was the **MediaPipe model looking at every frame even with no hand in view**: `hand_idle_poll_s` (**Idle model poll**, 5 s default) drops it to 4 looks a second once your hand has been gone that long and wakes within 0.25 s of a hand returning — measured 1.21 → 0.43 core-seconds/second on this box. Turn the yield off with **⚙ SETTINGS → "Yield when the machine is busy"** (`hand_yield_busy`, on by default). The dot is capped at one halving even at the worst level so it never goes numb; the panel takes the second cut. Full story in §7.21 |
| Laptop fan runs hard / the whole machine feels hot while a hand is being tracked, even though JARVIS "only" shows a dot (`r37`) | The dot was never the cost — **MediaPipe looking at every camera frame** was, and neither r34's idle poll (only fires when your hand has *left*) nor its yield (dot + HUD only) ever slowed the detector itself. Since `2026-10-17.r37` the detector has its own speed limit: **⚙ SETTINGS → Hand tracking → "Model looks a second"** (`hand_detect_fps`, default 20 — try 10–15 on a hot laptop; `0` = every frame like before), and the busy-machine yield now steps that rate down too (two-thirds at level 1, one-third at level 2) on top of the dot and panel. The dot still glides smoothly; only the model's CPU burn drops. His health line reads `looking N times a second, cap M/s` and names it when the machine is holding him down. Panic button: **Ctrl+Shift+H** closes the camera and stops the model in one keystroke (or say *"stop hand tracking"*). Full story in §7.24 |
| His panel keeps flashing, "kicking me out", or jumping back and forth — worse when something is written to the log (`r35`) | Two causes, both fixed in `r35`. (1) The r34 variable `_hud_paint_step` had quietly broken the guard and taskbar timers, which still ran off `self.t % 15` / `% 90` — a step of 3/5/10 made them fire on a stuttering clock. They are on monotonic time now (guard 0.5 s, taskbar 3 s). (2) The click-through HUD, when your pointer passed over one of JARVIS's own controls (the typing bar, the toolbar, **or the solid log column on the right**), was dropping `WS_EX_LAYERED` to go solid, and re-adding that style **re-composites the whole window** — the visible flash. It now keeps the layer style steady and only moves the `WS_EX_TRANSPARENT` bit while tracking is armed. If you still see it, turn the whole feature off with **⚙ SETTINGS → "Let my gestures click through my panel"** (or say *"click through off"* / Ctrl+Shift+C). Full story in §7.22 |
| Still a faint flash or focus-steal every few seconds after `r35` (`r35`, finished in `r36`) | `r35` *reduced* the flap but left two `SetWindowPos(..., SWP_FRAMECHANGED)` calls standing — the one call that repaints the **whole** window. (1) `reveal_taskbar` re-framed on its 3-second heartbeat even when the taskbar style had not moved, and did so **without `SWP_NOACTIVATE`**, so a re-frame could take focus off whatever you were typing in — the literal "kicked me out". (2) The click-through flip re-framed on every solid↔transparent transition (~12× a second) even though the layer style stayed put. Since `2026-10-16.r36` both are **idempotent**: the taskbar re-frame runs only when the exstyle actually changed (or until the button is first confirmed), always with `SWP_NOACTIVATE`; and `_set_panel_click_through` only re-frames / redraws when the **layered** bit genuinely moves, never for a transparent-only flip. Verified by counting `SetWindowPos` calls against a hidden window — a flip that keeps the layer now makes **zero**. If any flash survives, say *"click through off"* (Ctrl+Shift+C) to stop the click-through path entirely, and tick **"Show the communication log"** off (the **LOG** button) to drop the solid column the pointer used to cross. Full story in §7.23 |
| I want the whole screen for the panel / the log column is in the way (`r35`) | Press the **LOG** button at the right of the bottom bar (it reads `LOG: ON` / `LOG: OFF`), say **"hide the log"** («απόκρυψε το αρχείο») / **"show the log"** («δείξε το αρχείο»), or use **⚙ SETTINGS → "Show the communication log"**. Hiding it gives the canvas the full window width; what JARVIS would have printed still shows on the panel as his latest transmission line. Remembered in `config.json` → `hud_show_log`. Full story in §7.22 |
| I said **minimise** (or asked for a hologram) and he **disappeared** — "dont throw me out of the app!" (`MK 43`; `MK 44` got it wrong, fixed in `MK 45`) | Until `MK 43` a minimise *parked* the panel as a 1×1 window **off the screen** and left only a small "JARVIS - click" chip, which is exactly the feeling of being kicked out of your own app. `MK 44` then shrank the whole **window** into a corner of the **screen** — *"not like this! I said keep me inside of the app i mean looking at the grid and jarvis's ui!"*. Since `MK 45` a minimise touches **only where the reactor is drawn**: same window, same size, same place, grid, brackets, SYSTEM STATUS block, clock, transmission lines and log all exactly as they were, with the glowing circle shrunk into a corner *of the panel* and still animating. Nothing is hidden, iconified, folded away or closed, so he is still listening and there is no window state for anything to fight over. Press the **dash (—)** again, or say *"come back"* / «έλα πίσω», for the big circle in the middle. The same route is what a **hologram preview** does, and a hologram that finishes will not undo a circle you had minimised yourself. Nothing to configure and nothing to migrate: an older `config.json` simply gets the defaults. Full story in §7.36 |
| The minimised circle is in the wrong corner, too big or too small (`MK 45`) | **⚙ SETTINGS → MINIMISED REACTOR → "Minimise the circle to"** (a four-corner menu, `hud_tuck_corner`, default *bottom right*) and **"Circle width"** (140–620 px, `hud_tuck_w`, default 470). APPLY re-placed a live corner reactor **in place** — it moves to the new corner or size without ever going back to the middle first, and `re_compact()` reports `corner reactor is now 470 pixels in the bottom right`. The band he fits into keeps him clear of the clock strip (132 px), the reply lines (112 px) and the status block (236 px in the top-left corner), and a canvas too small for what you asked gets the 30 px minimum it needs to stay a circle rather than a clipped arc. Voice: *"minimise jarvis"*, *"make the circle small"*, *"put yourself in the corner"*, *"go to the corner"*, «ελαχιστοποίησε με», «μίκρυνε τον κύκλο» |
| Saying *"come back"* gave me the small circle back instead of the big one, or his answer about his own panel was wrong half the time (`MK 44` lesson, `MK 45` behaviour) | Two rules, both asserted by tests. (1) **`full=`**: an *automatic* raise (the visibility guard, a notification, a hologram finishing) deliberately stays quiet and leaves the reactor where **you** put it, because something else moved him and you did not ask to be brought forward; **your own words** raise with `attention(full=True)`, which is what calls `_exit_compact()` and brings the big circle back to the middle. (2) The wording used to be read **after** the raise was queued — `_ui_call` only queues on the real panel, so the state read answered whichever way the race fell and the same sentence promised different things twice in a row. `MK 45` samples `is_compact()` and `compact_plan()` **before** anything is queued, and they read only `config` values, never Tk, so a worker thread can describe the panel safely (`winfo_*` off the Tk thread raises *'main thread is not in main loop'*). If he ever hands you the corner circle when you asked for the full panel, say it again — the second *"come back"* has no race in it. §7.36 |
| The hologram's ground shadow / base is cut off at the bottom of the screen, or the picture looks small on a 1080p panel (`MK 44`) | The art is baked at **1286×962** (37.9 % more pixels than `MK 43`), the display box is the screen minus 56/110 px, and two rules hold it in place: `_fit()` draws a frame at **native size** rather than subsampling it whenever it already fits (its shrink floor is 1.0, not 0.55), and `_place()` puts the window at `y = min(y, sh - ch)` so the caption and the base are on screen (on 1920×1080: `1338x1044+291+36`, bottom edge exactly on the screen line). Also fixed here: **Python 3.14 changed `PhotoImage.zoom()`/`.subsample()` into calls that RETURN A NEW IMAGE** instead of resizing in place, so every scaling branch in JARVIS had silently never scaled anything on this machine. `resample_photo()` is the one helper that is right on both versions — if you are on 3.13 or older nothing changes, on 3.14 the zoomed 4K picture is now real. Full story in §7.35 |
| Turning the hologram round still costs a visible beat, and the `hologram\` folder is huge (`MK 43` art, improved in `MK 44`) | Tk's PNG reader, not the canvas, is what pays for a spin — and `_mk43_gen_holo3d.py` now writes each frame as a **lossless 8-bit indexed PNG** when its own colours fit a 256-entry palette (the palette is built from the pixels, so the picture is **unchanged**: a pixel-for-pixel re-bake of all 320 frames verifies identical; 300 frames are indexed, the 20 busiest stay truecolour rather than band). Measured the way a hologram holds them: **95.4 → 70.3 ms** per angle, **1571 → 1182 ms** for a whole turn, and the folder went **10.0 → 6.9 MB** in each of the three copies. Frames are still decoded lazily and cached per angle (`_ensure_frame`, with a 30 ms ceiling so a fast drag cannot queue a flood), so a hologram watched from the front decodes exactly one picture. If your `hologram\` folder predates `MK 44`, re-run `python _mk43_gen_holo3d.py` (it rewrites all three folders from scratch) or copy the folder from a fresh bundle — a mix of old and new files is fine to read but wastes the win. `hud_calm_fps` is **still 12**; the panel got cheaper to paint instead (a minimised HUD is 35 motion items in ~1.8 ms against 96 in ~4.4 ms). Full story in §7.35 |

## 9. Architecture

```
Microphone ──> VoiceInput thread ──┐
                                   ├──> event queue ──> Tk main loop (HUD ~30 FPS)
Text input bar ────────────────────┘         │
Clipboard picture (Ctrl+Shift+V) ────────────┤
Screen capture (Ctrl+Shift+S, worker thread) ┤
jarvis_timers.json <── Scheduler thread ─────┘  (fires "timer_fire" events)
                                             v
                                     CommandProcessor (built-in intents)
                                        │            │
                              AdminConsole (PIN,     │ fallback chain
                              profiles, tools)       v
                                             │  AIBrain: API key -> Ollama -> Wikipedia
                                             v            (text or text+image)
                          VoiceOutput thread: Piper -> edge-tts -> pyttsx3 -> System.Speech
```

Threads never touch Tkinter directly — they post events to one queue drained
by the animation loop. Swap the AI by replacing `AIBrain.ask()`; swap voices by
editing the backend chain in `VoiceOutput` (`reconfigure()` re-selects the
engine live, on the voice thread, so a profile switch takes effect with no
restart). `AdminConsole` is a small state machine fed through the same
`CommandProcessor.handle()` path, so typed and spoken input behave identically
inside it; it writes replies with `display_only` and masks PIN input before it
reaches the log. `Scheduler` is deliberately dependency-free: a plain-JSON
file, an `RLock`, one daemon thread that polls twice a second and posts
`timer_fire` events, so alerting follows the same queue rule as everything
else and the HUD countdown is drawn from `timers.upcoming()` on the main
thread. Screen and clipboard capture are subprocesses (PowerShell + .NET
`System.Drawing`), never imports, and any Tk touch they need is marshalled
through `JarvisApp._ui_call`.

Two things since `MK 42-8` fit the same rules rather than adding new ones. Arithmetic is answered by
`math_answer()` **before** `AIBrain.ask()` is ever consulted, so a sum needs no thread, no key and no
internet; and the boot loading screen (§7.43) is a **paint mode of the panel's own fullscreen canvas**, not
another window — `boot()` runs on the Tk thread and pumps `root.update()` between stages, so the animation
comes from the loop that already exists and there is no second topmost window that could hold focus, refuse
to close, or need `_make_no_activate()`.

## 10. Future upgrade ideas

- Split into modules (ui.py, voice.py, commands.py...) — classes are already isolated.
- Real microphone-level waveform via `sounddevice`.
- Streaming AI responses (speak sentence-by-sentence as tokens arrive).
- Email/calendar integration, smart-home control, plugin "skills" folder.
- Camera face-detection overlay for the full movie effect.
