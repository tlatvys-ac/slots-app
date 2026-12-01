#!/bin/sh
# Encode the lossless renders in $1 (default /tmp/slots-shots/final) into
# ../../images: AVIF via avifenc (never sips: Firefox rejects sips' tiled
# AVIFs) plus the smaller of JPEG q85 / PNG as the fallback.
set -e
SRC=${1:-/tmp/slots-shots/final}
OUT=$(cd "$(dirname "$0")/../../images" && pwd)
avif() { avifenc -q "$2" -s 4 -y 420 --cicp 1/13/1 -r full "$SRC/$1.png" "$OUT/$1.avif" >/dev/null; }
fallback() {   # keep whichever of JPEG q85 / PNG is smaller
  sips -s format jpeg -s formatOptions 85 "$SRC/$1.png" --out "/tmp/$1.jpg" >/dev/null
  if [ "$(stat -f %z "/tmp/$1.jpg")" -lt "$(stat -f %z "$SRC/$1.png")" ]; then
    mv "/tmp/$1.jpg" "$OUT/$1.jpg"; rm -f "$OUT/$1.png"; echo "$1: jpg"
  else
    cp "$SRC/$1.png" "$OUT/$1.png"; rm -f "/tmp/$1.jpg" "$OUT/$1.jpg"; echo "$1: png"
  fi
}
for n in mask wheel leading slot strip; do avif $n 65; fallback $n; done
for n in panel-create panel-convert panel-more; do avif $n 75; fallback $n; done
# the poster and share image are JPEG only
sips -s format jpeg -s formatOptions 85 "$SRC/hero-poster.png" --out "$OUT/hero-poster.jpg" >/dev/null
sips -s format jpeg -s formatOptions 85 "$SRC/og.png" --out "$OUT/og.jpg" >/dev/null
cp "$SRC/hero.mp4" "$OUT/hero.mp4"
cp "$SRC/icon-32.png" "$OUT/favicon-32.png"
cp "$SRC/icon-64.png" "$OUT/favicon.png"
cp "$SRC/apple-touch-icon.png" "$OUT/apple-touch-icon.png"
ls -l "$OUT"
