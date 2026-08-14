#!/bin/bash
# Generate a tiny sample HEIC (and a JPEG) for testing the converter.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p out

# Minimal PNG (32x32 gradient) generated without any image library.
/usr/bin/python3 - <<'PY'
import struct, zlib
w = h = 32
rows = []
for y in range(h):
    row = bytearray([0])  # filter: none
    for x in range(w):
        row += bytes((x * 8, y * 8, 255 - x * 8, 255))
    rows.append(bytes(row))
raw = b"".join(rows)
def chunk(t, d):
    c = struct.pack(">I", len(d)) + t + d
    return c + struct.pack(">I", zlib.crc32(t + d) & 0xFFFFFFFF)
png = (b"\x89PNG\r\n\x1a\n"
       + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
       + chunk(b"IDAT", zlib.compress(raw))
       + chunk(b"IEND", b""))
open("out/sample.png", "wb").write(png)
PY

# sips (built into macOS) writes HEIC from the PNG.
sips -s format heic out/sample.png --out out/sample.heic >/dev/null

echo "Created:"
ls -la out/
