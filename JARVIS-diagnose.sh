#!/bin/bash
# JARVIS diagnose - one file, no install, no sudo.
#
# Run it on the tablet, signed in to the same desktop session JARVIS runs in:
#
#     bash JARVIS-diagnose.sh
#
# It writes ~/jarvis-diagnose.txt and prints progress as it goes, so a slow
# sound server never looks like a script that did nothing. EVERY subprocess has
# a deadline; nothing here can wait forever. Nothing is changed or deleted.
# JARVIS itself is opened twice, briefly, and closed again.

OUT="$HOME/jarvis-diagnose.txt"
INSTALL="${JARVIS_INSTALL:-/usr/share/jarvis}"
TDIR="$(mktemp -d "${TMPDIR:-/tmp}/jarvis-diag.XXXXXX")"
trap 'rm -rf "$TDIR"' EXIT

# timeout may be absent on a very old image; fall back to running as-is.
T() { if command -v timeout >/dev/null 2>&1; then timeout "$@"; else shift; "$@"; fi; }

{
  echo "JARVIS diagnose"
  echo "date       : $(date)"
  echo "user       : $(id)"
  echo "kernel     : $(uname -a)"
  echo "desktop    : ${XDG_CURRENT_DESKTOP:-?} session=${XDG_SESSION_TYPE:-?} display=${DISPLAY:-?} wayland=${WAYLAND_DISPLAY:-?}"
  echo "python     : $(command -v python3) $(python3 --version 2>&1)"
  echo "package    : $(T 10 dpkg -s jarvis 2>/dev/null | grep -E '^(Status|Version):' | tr '\n' ' ')"
  echo "install    : $(ls -ld /usr/share/jarvis 2>&1)"
  echo "data dir   : $(ls -ld "${XDG_DATA_HOME:-$HOME/.local/share}/JARVIS" 2>&1)"
  echo

  echo "=== 1. Tk ==="
  T 20 python3 -u - <<'PY' 2>&1
try:
    import tkinter
    print("tkinter", tkinter.TkVersion)
except Exception as exc:
    print("tkinter MISSING:", exc)
PY
  echo

  echo "=== 2. sound server ==="
  echo "-- pactl info --"
  T 3 pactl info 2>&1 | head -20
  echo "-- sinks (outputs) --"
  T 2 pactl list short sinks 2>&1
  echo "-- sources (inputs) --"
  T 2 pactl list short sources 2>&1
  echo "-- wpctl status --"
  command -v wpctl >/dev/null && T 2 wpctl status 2>&1 | head -40 || echo "wpctl not installed"
  echo "-- aplay -l --"
  T 2 aplay -l 2>&1
  echo "-- arecord -l --"
  T 2 arecord -l 2>&1
  echo "-- /dev/snd --"
  ls -l /dev/snd 2>&1
  echo "-- player programs --"
  for p in pw-play paplay aplay; do printf '%-8s %s\n' "$p" "$(command -v $p || echo missing)"; done
  echo "-- recorder programs --"
  for p in parec arecord; do printf '%-8s %s\n' "$p" "$(command -v $p || echo missing)"; done
  echo "-- in-process libraries --"
  T 4 ldconfig -p 2>/dev/null | grep -E 'libpulse-simple|libpulse\.so|libasound\.so' | head -10
  echo

  echo "=== 3. JARVIS own audio + config + piper tests ==="
  (cd / && PYTHONPATH="$INSTALL" T 90 python3 -u - <<'PY' 2>&1
import os, subprocess, tempfile, threading, wave

try:
    import jarvis
except Exception as exc:
    print("import jarvis FAILED:", exc)
    raise SystemExit

cfg = jarvis.load_config()
print("build          :", jarvis.BUILD)
print("res_dir        :", jarvis.res_dir())
print("data_dir       :", jarvis.data_dir())
print("config file    :", jarvis.CONFIG_FILE)
print("config error   :", repr(jarvis.CONFIG_PARSE_ERROR))
print("speech key     :", "present" if cfg.get("stt_api_key") else "MISSING",
      "provider:", cfg.get("stt_provider"))
print("tts backend    :", cfg.get("tts_backend"))
print("piper_dir cfg  :", repr(cfg.get("piper_dir")))
print("piper search   :", jarvis.voice_search_dirs(cfg.get("piper_dir", "")))
print("pulse sources  :", jarvis.pulse_source_names())
print("alsa cards     :", jarvis.alsa_capture_cards())
print("sound libs     :", jarvis.linux_sound_libs())
print("audio player   :", jarvis.audio_player())
print("espeak         :", jarvis.espeak_program())


def bounded(fn, seconds, label):
    """Run fn in a thread; report a hang instead of hanging the script."""
    box = {}

    def run():
        try:
            box["value"] = fn()
        except Exception as exc:
            box["error"] = "%s: %s" % (type(exc).__name__, exc)

    t = threading.Thread(target=run, daemon=True)
    t.start()
    t.join(seconds)
    if t.is_alive():
        print(label, "TIMED OUT after %d s (this is the hang to report)" % seconds)
        return None, True
    if "error" in box:
        print(label, "RAISED", box["error"])
        return None, False
    return box.get("value"), False


# piper: find it the same way the voice engine does, render a clip, play it.
class Stub:
    def _find_greek_voice(self, directory, primary):
        return ""


stub = Stub()
stub.cfg = cfg
try:
    found = jarvis.VoiceOutput._find_piper(stub)
except Exception as exc:
    found = False
    print("find piper     : EXCEPTION", exc)
print("find piper     :", found,
      getattr(stub, "_piper_exe", ""), getattr(stub, "_piper_model", ""))
wav = os.path.join(tempfile.gettempdir(), "jarvis_diag_piper.wav")
try:
    if found:
        cmd = [stub._piper_exe, "-m", stub._piper_model, "-f", wav, "-q"]
        data = os.path.join(stub._piper_dir, "espeak-ng-data")
        if os.path.isdir(data):
            cmd += ["--espeak_data", data]
        r = subprocess.run(cmd, input=b"Hello, this is a voice test.\n",
                           cwd=stub._piper_dir, capture_output=True, timeout=45)
        print("piper render   : exit", r.returncode,
              "wav", os.path.isfile(wav),
              "stderr", (r.stderr or b"").decode("utf-8", "ignore")[-300:])
        if os.path.isfile(wav):
            with wave.open(wav, "rb") as w:
                print("piper wav      : %.2f s %d Hz %d ch" %
                      (w.getnframes() / float(w.getframerate()),
                       w.getframerate(), w.getnchannels()))
            bounded(lambda: jarvis.play_wav_inprocess(wav), 15, "play inproc    :")
except Exception as exc:
    print("piper render   : FAILED", exc)

# microphone: open the same ladder the app uses and read one second.
try:
    opened = bounded(lambda: jarvis.open_linux_stream(True, 16000, 1), 20,
                     "mic open       :")
    stream, refusals = opened[0] if opened[0] else (None, [])
    print("mic open       :", stream.label if stream else "FAILED",
          "refusals:", refusals[:6])
    if stream:
        try:
            got = bounded(lambda: stream.read(9600), 8, "mic read       :")
            data = got[0] or b""
            print("mic read       :", len(data), "bytes",
                  "peak", max([abs(int.from_bytes(data[i:i+2], "little", signed=True))
                               for i in range(0, len(data), 2)] or [0]))
        finally:
            bounded(lambda: stream.close(), 5, "mic close      :")
except Exception as exc:
    print("mic open       : EXCEPTION", exc)
PY
  )
  echo

  echo "=== 4. does this desktop put a dialog above a borderless topmost panel? ==="
  (cd / && PYTHONPATH="$INSTALL" T 30 python3 -u - <<'PY' 2>&1
import time
try:
    import tkinter as tk
except Exception as exc:
    print("no tkinter:", exc)
    raise SystemExit
try:
    r = tk.Tk()
    r.overrideredirect(True)
    r.geometry("1200x760+0+0")
    r.attributes("-topmost", True)
    r.update()
    w = tk.Toplevel(r)
    w.title("JARVIS diagnostic dialog")
    tk.Label(w, text="diagnostic window").pack(padx=40, pady=30)
    w.update_idletasks()
    w.deiconify()
    w.lift()
    w.attributes("-topmost", True)
    r.attributes("-topmost", False)
    w.lift()
    for _ in range(20):
        r.update()
        time.sleep(0.02)
    print("dialog mapped  :", w.winfo_ismapped(),
          "viewable", w.winfo_viewable(),
          "geometry", w.geometry())
    # Same again with the panel withdrawn, which is the fix under test.
    w.withdraw()
    r.withdraw()
    r.update()
    time.sleep(0.2)
    w.deiconify()
    w.lift()
    w.attributes("-topmost", True)
    for _ in range(20):
        r.update()
        time.sleep(0.02)
    print("with panel gone:", w.winfo_ismapped(),
          "viewable", w.winfo_viewable(),
          "geometry", w.geometry())
    w.destroy()
    r.destroy()
except Exception as exc:
    print("tk window test FAILED:", type(exc).__name__, exc)
PY
  )
  echo

  echo "=== 5. JARVIS boot probe (25 s) ==="
  if command -v jarvis >/dev/null 2>&1; then
    JARVIS_BOOT_PROBE=1 T 25 jarvis >"$TDIR/probe.log" 2>&1
    tail -20 "$TDIR/probe.log"
  else
    echo "jarvis command not found on PATH"
  fi
  probe="${XDG_DATA_HOME:-$HOME/.local/share}/JARVIS/jarvis-boot-probe.txt"
  echo "-- $probe --"
  [ -f "$probe" ] && grep -E 'speech key|state files|config|voice|piper|microphone|mic |panel font|sound|error|FAILED' "$probe" || echo "probe file missing"
  echo

  echo "=== 6. JARVIS run for 12 s, all output ==="
  if command -v jarvis >/dev/null 2>&1; then
    T 12 jarvis >"$TDIR/run.log" 2>&1
    echo "run exit: $?"
    tail -120 "$TDIR/run.log"
  else
    echo "jarvis command not found on PATH"
  fi
  diag="${XDG_DATA_HOME:-$HOME/.local/share}/JARVIS/jarvis-launch-diag.txt"
  echo "-- $diag --"
  [ -f "$diag" ] && tail -60 "$diag" || echo "launch diag missing"
} 2>&1 | tee "$OUT"

{
  echo
  echo "=== end of report ==="
} >> "$OUT"

echo
echo "Wrote $OUT"
echo "Send that file back."
