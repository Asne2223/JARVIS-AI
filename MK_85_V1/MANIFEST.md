# JARVIS MK-85 V1 (build stamp `MK_85_FINAL-30`)

The last build of the V1 line, frozen on 2026-11-17 before the V2 revamp.

This folder is a complete, restorable copy. Nothing here is written to by the
builders - `make_exe.py` and `make_deb.py` write to `RELEASES/` above it, so a
V2 build can never overwrite V1.

## What is here

| file | bytes | MD5 |
|---|---|---|
| `JARVIS-MK_85.exe` | 82,368,992 | `017339114bb446756611e1852392b474` |
| `jarvis.deb` | 46,575,888 | `a760aa8140eb36b2fe6eefd4e19f129d` |
| `jarvis.py` | 2,012,734 | `c07ccb7ae0c885f9773371a22d36606c` |
| `config.json` | 4,068 | shipped settings, 131 keys |
| `README.md` | 501,180 | docs as shipped with V1 |

The `.md5` files next to each artifact are the ones the builders wrote; the
table above was computed again from the copies in this folder.

## What V1 was

- Online brain on the owner's **Groq** key, tiered:
  - heavy `openai/gpt-oss-120b`
  - general chat / tool calling `qwen/qwen3.8-27b`
  - fast replies `openai/gpt-oss-20b`
  - speech-to-text `whisper-large-v3-turbo`
- Fish Audio voice: key in `config.json`, reference `612b878b113047d9a770c069c8b4fdfe`,
  model `s2.1-pro-free`, WAV playback, edge-tts `el-GR` for Greek.
- Panel: the MK 85 multi-layer reactor (`reactor_style: "arc"`) with the four
  style choices `arc`, `core`, `shell`, `dial`.
- Settings in its own window (`Toplevel`), opened with `?` / SETTINGS.
- Boot screen: the MK 85 boot log lines.
- Published to JARN (Tony_Stark) as `MK_85_FINAL-30`, deb + exe + sidecars.

## How to go back to V1

Source only:

    copy RELEASES\MK_85_V1\jarvis.py .
    copy RELEASES\MK_85_V1\config.json .

A whole V1 artifact:

    RELEASES\MK_85_V1\JARVIS-MK_85.exe     (Windows, one file)
    RELEASES\MK_85_V1\jarvis.deb           (Debian/Ubuntu, sudo apt install ./jarvis.deb)

Check both with the MD5 column before you trust a copy.
