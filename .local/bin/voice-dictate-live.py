#!/usr/bin/env python3
"""Live preview for voice-dictate.

Reads the WAV file that voice-dictate's recorder keeps growing, transcribes
the last few seconds locally with faster-whisper, and shows the partial text
in a replaceable desktop notification. The final, accurate transcript still
comes from Groq when recording stops.
"""

from __future__ import annotations

import argparse
import os
import signal
import subprocess
import sys
import time
from pathlib import Path

# The xet download backend can hang on slow links; the classic HTTP path is fine.
os.environ.setdefault("HF_HUB_DISABLE_XET", "1")

import numpy as np
from faster_whisper import WhisperModel

SAMPLE_RATE = 16000
BYTES_PER_SAMPLE = 2

# Tiny whisper invents these from room noise; harmless for a preview to drop
# them, the final Groq transcript is unaffected.
PREVIEW_NOISE = {
    "you",
    "thank you",
    "thanks",
    "bye",
    "the end",
    "please subscribe",
    "subscribe",
    "شكرا",
    "شكراً",
    "شكرًا",
}


def log(msg: str) -> None:
    print(f"{time.strftime('%F %T')} {msg}", flush=True)


def wav_data_offset(path: Path) -> int | None:
    """Offset of the PCM payload in a (possibly still being written) WAV."""
    try:
        with path.open("rb") as fh:
            header = fh.read(4096)
    except OSError:
        return None
    if len(header) < 12 or header[:4] != b"RIFF":
        return None
    idx = header.find(b"data")
    if idx < 0:
        return None
    return idx + 8


def notify(summary: str, body: str, notify_id: int, timeout_ms: int = 300000) -> None:
    try:
        subprocess.run(
            [
                "notify-send",
                "-a",
                "Voice Dictate",
                "-r",
                str(notify_id),
                "-t",
                str(timeout_ms),
                summary,
                body,
            ],
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
    except OSError:
        pass


def read_new_audio(path: Path, offset: int, already: int) -> bytes:
    try:
        with path.open("rb") as fh:
            fh.seek(0, os.SEEK_END)
            size = fh.tell()
            if size <= offset + already:
                return b""
            fh.seek(offset + already)
            return fh.read(size - offset - already)
    except OSError:
        return b""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--wav", required=True)
    parser.add_argument("--model", default="tiny")
    parser.add_argument("--lang", default="auto")
    parser.add_argument("--prompt", default="")
    parser.add_argument("--model-dir", default=str(Path.home() / ".local/share/voice-dictate/models"))
    parser.add_argument("--notify-id", type=int, default=9101)
    parser.add_argument("--max-seconds", type=float, default=300)
    parser.add_argument("--window-seconds", type=float, default=25)
    parser.add_argument("--threads", type=int, default=2)
    parser.add_argument("--min-rms", type=float, default=0.01)
    parser.add_argument("--finish-bin", default=str(Path.home() / ".local/bin/voice-dictate"))
    args = parser.parse_args()

    wav = Path(args.wav)
    language = None if args.lang in ("", "auto") else args.lang
    model: WhisperModel | None = None
    started = time.monotonic()

    stopping = False

    def on_term(_signum: int, _frame: object) -> None:
        nonlocal stopping
        stopping = True

    signal.signal(signal.SIGTERM, on_term)
    signal.signal(signal.SIGINT, on_term)

    offset: int | None = None
    buf = bytearray()
    last_text = ""
    last_decode = 0.0

    log(f"live: waiting for {wav} model={args.model} lang={args.lang}")
    while not stopping:
        if args.max_seconds > 0 and time.monotonic() - started > args.max_seconds:
            log(f"live: max duration {args.max_seconds:.0f}s reached, finishing")
            notify("⏱️ وصلنا للحد الأقصى", "بوقف التسجيل وأفرغه", args.notify_id, 5000)
            try:
                subprocess.Popen(
                    [args.finish_bin, "--finish"],
                    stdin=subprocess.DEVNULL,
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                    start_new_session=True,
                )
            except OSError as exc:
                log(f"live: cannot run finish: {exc}")
            return 0

        if offset is None:
            offset = wav_data_offset(wav)
            if offset is None:
                time.sleep(0.15)
                continue

        chunk = read_new_audio(wav, offset, len(buf))
        if chunk:
            buf.extend(chunk)

        if model is None and buf:
            log("live: loading model")
            model = WhisperModel(
                args.model,
                device="cpu",
                compute_type="int8",
                cpu_threads=max(1, min(args.threads, os.cpu_count() or 1)),
                download_root=args.model_dir,
            )
            log("live: model ready")

        now = time.monotonic()
        if model is not None and buf and now - last_decode >= 1.0:
            last_decode = now
            audio = np.frombuffer(bytes(buf), dtype=np.int16).astype(np.float32) / 32768.0
            window = audio[-int(args.window_seconds * SAMPLE_RATE):]
            rms = float(np.sqrt(np.mean(window * window))) if window.size else 0.0
            if rms < args.min_rms:
                continue
            try:
                segments, _info = model.transcribe(
                    window,
                    language=language,
                    beam_size=1,
                    best_of=1,
                    temperature=0.0,
                    condition_on_previous_text=False,
                    without_timestamps=True,
                    vad_filter=False,
                    initial_prompt=args.prompt or None,
                )
                text = " ".join(seg.text.strip() for seg in segments).strip()
                if audio.size > window.size and text:
                    text = "… " + text
            except Exception as exc:  # keep the preview alive on decode errors
                log(f"live: decode error: {exc}")
                time.sleep(0.3)
                continue
            text = " ".join(text.split())
            norm = text.lower().strip(" .,!?؟،")
            if audio.size < 12 * SAMPLE_RATE and norm in PREVIEW_NOISE:
                text = ""
            if text and text != last_text:
                last_text = text
                shown = text if len(text) <= 240 else "…" + text[-240:]
                notify("🎙️ بيسجل…", shown, args.notify_id)
                log(f"live: {text}")

        time.sleep(0.1)

    log("live: stopped")
    return 0


if __name__ == "__main__":
    sys.exit(main())
