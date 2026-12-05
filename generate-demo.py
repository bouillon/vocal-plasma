#!/usr/bin/env python3
"""Generate demo MP3 files (one per voice) into demos/.

The files are published as release assets by ./release.
"""

from pathlib import Path

import numpy as np
import soundfile as sf  # type: ignore[import-untyped]
from numpy.typing import NDArray

from kokoro_tts.core import generate_speech, generate_speech_ru

DEMO_TEXT = "Hello! This is Vocal Plasma, a high-quality text-to-speech system for KDE Plasma desktop. Select any text and press Alt Escape to hear it spoken."
# Latin names spelled in Cyrillic so the Russian voice pronounces them; owner checks by ear
DEMO_TEXT_RU = "Здравствуйте! Это Вокал Плазма, качественная система озвучивания текста для рабочего стола Кей-Ди-И Плазма. Выделите любой текст и нажмите Альт Эскейп, чтобы услышать его."

# English voices (Kokoro)
VOICES = {
    "af_sky": "American Female - Sky",
    "am_adam": "American Male - Adam",
    "bf_emma": "British Female - Emma",
    "bm_george": "British Male - George",
}
RU_VOICE = ("irina", "Russian Female - Irina")

OUTPUT_DIR = Path("demos")
ASSET_GLOB = "vocal-plasma-demo-*.mp3"


def save(name: str, samples: NDArray[np.float32], sample_rate: int) -> None:
    path = OUTPUT_DIR / f"vocal-plasma-demo-{name}.mp3"
    sf.write(path, samples, sample_rate, format="MP3")  # type: ignore[reportUnknownMemberType]
    print(f"  Saved: {path}")


def main() -> None:
    OUTPUT_DIR.mkdir(exist_ok=True)
    # drop old demos (including the former WAV output) so none ship stale
    for old in [*OUTPUT_DIR.glob("*.wav"), *OUTPUT_DIR.glob(ASSET_GLOB)]:
        old.unlink()

    print(f"Text: {DEMO_TEXT}\n")
    for voice_id, voice_name in VOICES.items():
        print(f"Generating: {voice_name}...")
        samples, sample_rate = generate_speech(DEMO_TEXT, voice=voice_id)
        save(voice_id, samples, sample_rate)

    print(f"\nGenerating: {RU_VOICE[1]}...\nText: {DEMO_TEXT_RU}")
    samples, sample_rate = generate_speech_ru(DEMO_TEXT_RU)
    save(RU_VOICE[0], samples, sample_rate)

    print(f"\nDone. Demo files in: {OUTPUT_DIR}/")


if __name__ == "__main__":
    main()
