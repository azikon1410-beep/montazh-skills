#!/bin/bash
# Linux port of export.ps1: platform-specific encoding for rendered shorts.
# Usage: bash export.sh INPUT_DIR [youtube|tiktok|instagram|all] [OUTPUT_DIR]
set -e
IN="$1"; PLAT="${2:-all}"; OUT="${3:-./shorts}"
[ -d "$IN" ] || { echo "Input directory not found: $IN"; exit 1; }
mkdir -p "$OUT"
COMMON=(-af loudnorm=I=-14:TP=-1:LRA=11 -pix_fmt yuv420p -movflags +faststart)
[ "$PLAT" = all ] && PLATS="youtube tiktok instagram" || PLATS="$PLAT"
for f in "$IN"/short_*.mp4; do
  [ -e "$f" ] || continue
  num=$(basename "$f" .mp4); num=${num#short_}
  for p in $PLATS; do
    case $p in
      youtube)   sfx=_yt; A=(-c:v libx264 -preset slow -b:v 12M -maxrate 14M -bufsize 24M -profile:v high -level 4.2 -c:a aac -b:a 192k -ar 48000);;
      tiktok)    sfx=_tt; A=(-c:v libx264 -preset slow -crf 18 -maxrate 10M -bufsize 20M -c:a aac -b:a 128k -ar 44100);;
      instagram) sfx=_ig; A=(-c:v libx264 -preset slow -b:v 4500k -maxrate 5000k -bufsize 10M -profile:v high -level 4.2 -c:a aac -b:a 128k -ar 44100);;
      *) echo "Unknown platform: $p"; continue;;
    esac
    o="$OUT/short_${num}${sfx}.mp4"
    ffmpeg -y -hide_banner -loglevel error -i "$f" "${A[@]}" "${COMMON[@]}" "$o"
    echo "$o  $(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$o" | cut -d. -f1)s  $(du -m "$o" | cut -f1)MB"
  done
done
