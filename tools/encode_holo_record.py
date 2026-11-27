"""Encode real Godot captures, preserving their frame timing and shared palette."""
from pathlib import Path
import sys
from PIL import Image

root = Path(__file__).resolve().parents[1]
paths = sorted((root / (sys.argv[1] if len(sys.argv) > 1 else "tmp/holo-record")).glob("frame-*.png"))
if not paths:
    raise SystemExit("No captured frames")
samples = paths[::max(1, len(paths) // 16)]
board = Image.new("RGB", (240 * len(samples), 135))
for index, path in enumerate(samples):
    with Image.open(path) as image:
        board.paste(image.convert("RGB").resize((240, 135)), (240 * index, 0))
palette = board.quantize(colors=256, method=Image.Quantize.MEDIANCUT)
frames = []
for path in paths:
    with Image.open(path) as image:
        frames.append(image.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE))
output = root / "documentation/qa/oficina-holografica-v1/montagem-nascimento.gif"
frames[0].save(output, save_all=True, append_images=frames[1:], duration=50,
               loop=0, optimize=True, disposal=1)
with Image.open(output) as gif:
    duration = 0
    for index in range(gif.n_frames):
        gif.seek(index)
        duration += gif.info.get("duration", 0)
    print(f"{output}\n{gif.size}, {gif.n_frames} frames, {duration / 1000:.2f}s, {output.stat().st_size / 1024 / 1024:.2f} MiB")
