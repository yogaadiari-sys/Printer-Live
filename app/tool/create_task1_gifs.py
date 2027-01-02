#!/usr/bin/env python3
"""Assemble the six whole-sheet preview GIFs from Flutter painter frames."""

from pathlib import Path
import shutil
from PIL import Image

ROOT = Path(__file__).resolve().parents[1] / "build" / "visual-previews"
TEMPLATES = ("T1", "T2", "T3", "T4", "T5", "T6")
EXPECTED_FRAMES = 17
GIF_SIZE = (768, 768)
FRAME_DURATION_MS = 95


def make_gif(template: str) -> Path:
    frame_dir = ROOT / "frames" / template
    frame_paths = sorted(frame_dir.glob("frame-*.png"))
    if len(frame_paths) != EXPECTED_FRAMES:
        raise RuntimeError(
            f"{template}: expected {EXPECTED_FRAMES} frames, found {len(frame_paths)}"
        )

    frames = []
    for path in frame_paths:
        with Image.open(path) as source:
            if source.size != (1536, 1536):
                raise RuntimeError(f"{path.name}: unexpected frame size {source.size}")
            frame = source.convert("RGB").resize(
                GIF_SIZE, Image.Resampling.LANCZOS
            )
            frames.append(
                frame.convert(
                    "P",
                    palette=Image.Palette.ADAPTIVE,
                    colors=256,
                )
            )

    output = ROOT / f"free-small-{template}-whole-sheet-curl.gif"
    try:
        frames[0].save(
            output,
            format="GIF",
            save_all=True,
            append_images=frames[1:],
            duration=FRAME_DURATION_MS,
            loop=0,
            optimize=True,
            disposal=2,
        )
    finally:
        for frame in frames:
            frame.close()

    with Image.open(output) as check:
        if check.size != GIF_SIZE or check.n_frames != EXPECTED_FRAMES:
            raise RuntimeError(
                f"{output.name}: invalid GIF size/frame count "
                f"{check.size}/{check.n_frames}"
            )
    return output


def main() -> None:
    if not ROOT.is_dir():
        raise SystemExit(f"Flutter preview output not found: {ROOT}")

    outputs = [make_gif(template) for template in TEMPLATES]
    frames_dir = ROOT / "frames"
    if frames_dir.exists():
        shutil.rmtree(frames_dir)

    readme = ROOT / "README.txt"
    existing = readme.read_text(encoding="utf-8") if readme.exists() else ""
    existing += (
        "\nGIF output:\n"
        + "".join(f"- {p.name}\n" for p in outputs)
        + f"Each GIF: {EXPECTED_FRAMES} frames, {GIF_SIZE[0]}x{GIF_SIZE[1]}, "
        + f"{FRAME_DURATION_MS} ms/frame, looping.\n"
    )
    readme.write_text(existing, encoding="utf-8")

    print(f"Validated {len(outputs)} GIF files:")
    for path in outputs:
        print(f"{path.name}: {path.stat().st_size} bytes")


if __name__ == "__main__":
    main()
