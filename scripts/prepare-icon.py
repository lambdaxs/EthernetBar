#!/usr/bin/env python3
"""Prepare a generated square PNG as a macOS .iconset."""

from collections import deque
from pathlib import Path
import sys

from PIL import Image, ImageFilter


SIZES = {
    "icon_16x16.png": 16,
    "icon_16x16@2x.png": 32,
    "icon_32x32.png": 32,
    "icon_32x32@2x.png": 64,
    "icon_128x128.png": 128,
    "icon_128x128@2x.png": 256,
    "icon_256x256.png": 256,
    "icon_256x256@2x.png": 512,
    "icon_512x512.png": 512,
    "icon_512x512@2x.png": 1024,
}


def remove_connected_white(image: Image.Image) -> Image.Image:
    rgb = image.convert("RGB")
    width, height = rgb.size
    pixels = rgb.load()
    visited = bytearray(width * height)
    queue: deque[tuple[int, int]] = deque()

    for x in range(width):
        queue.extend(((x, 0), (x, height - 1)))
    for y in range(height):
        queue.extend(((0, y), (width - 1, y)))

    while queue:
        x, y = queue.popleft()
        index = y * width + x
        if visited[index]:
            continue
        red, green, blue = pixels[x, y]
        if min(red, green, blue) < 238 or max(red, green, blue) - min(red, green, blue) > 12:
            continue
        visited[index] = 1
        if x > 0:
            queue.append((x - 1, y))
        if x + 1 < width:
            queue.append((x + 1, y))
        if y > 0:
            queue.append((x, y - 1))
        if y + 1 < height:
            queue.append((x, y + 1))

    mask = Image.new("L", (width, height), 255)
    alpha = mask.load()
    for index, transparent in enumerate(visited):
        if transparent:
            alpha[index % width, index // width] = 0
    mask = mask.filter(ImageFilter.GaussianBlur(0.6))

    result = image.convert("RGBA")
    result.putalpha(mask)
    return result


def main() -> None:
    if len(sys.argv) != 5:
        raise SystemExit("usage: prepare-icon.py SOURCE MASTER ICONSET_DIR ICNS")
    source, master, iconset, icns = map(Path, sys.argv[1:])
    iconset.mkdir(parents=True, exist_ok=True)
    prepared = remove_connected_white(Image.open(source))
    prepared = prepared.resize((1024, 1024), Image.Resampling.LANCZOS)
    prepared.save(master, format="PNG", optimize=True)
    for name, size in SIZES.items():
        prepared.resize((size, size), Image.Resampling.LANCZOS).save(
            iconset / name, format="PNG", optimize=True
        )
    prepared.save(
        icns,
        format="ICNS",
        append_images=[
            prepared.resize((size, size), Image.Resampling.LANCZOS)
            for size in (16, 32, 64, 128, 256, 512)
        ],
    )


if __name__ == "__main__":
    main()
