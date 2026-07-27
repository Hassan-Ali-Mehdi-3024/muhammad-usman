#!/usr/bin/env bash
# Pulls the last two videos from the old Netlify site into ./assets/video.
# Everything else already ships inside the zip.
#
# Run once from the project root:   bash get-assets.sh
#
# If you already have these two on your machine, skip this and copy them to
#   assets/video/lahore-minute.mp4       (was "min.mp4")
#   assets/video/innovation-fest.mp4     (was "university video.mp4")

set -uo pipefail

SRC="https://soft-salamander-3a1948.netlify.app"
OUT="assets"
mkdir -p "$OUT" "$OUT/video"

FILES=(
  "min.mp4|video/lahore-minute.mp4"
  "university%20video.mp4|video/innovation-fest.mp4"
)

TOTAL=${#FILES[@]}
OK=0
FAIL=0
i=0

echo "Downloading $TOTAL files from $SRC"
echo "-------------------------------------------------------"

for entry in "${FILES[@]}"; do
  remote="${entry%%|*}"
  local="${entry##*|}"
  i=$((i + 1))
  printf "[%02d/%02d] %-28s " "$i" "$TOTAL" "$local"

  if curl -fsSL --retry 3 --retry-delay 1 --max-time 180 "$SRC/$remote" -o "$OUT/$local"; then
    size=$(wc -c < "$OUT/$local" | tr -d ' ')
    if [ "$size" -lt 1000 ]; then
      echo "SUSPECT (${size} bytes — probably an error page, check it)"
      FAIL=$((FAIL + 1))
    else
      printf "ok  %6s KB\n" "$((size / 1024))"
      OK=$((OK + 1))
    fi
  else
    echo "FAILED"
    rm -f "$OUT/$local"
    FAIL=$((FAIL + 1))
  fi
done

echo "-------------------------------------------------------"
echo "Done: $OK downloaded, $FAIL failed."
echo "assets/ is now $(du -sh "$OUT" | cut -f1)"

if [ "$FAIL" -gt 0 ]; then
  echo
  echo "Some files failed. Grab them by hand from $SRC and drop them into"
  echo "$OUT/ using the names listed in this script."
  exit 1
fi

echo
echo "Optional: regenerate real poster frames for the two videos above"
echo "  ffmpeg -ss 5 -i assets/video/lahore-minute.mp4 -frames:v 1 -q:v 80 assets/poster/lahore-minute.webp -y"
echo "  ffmpeg -ss 5 -i assets/video/innovation-fest.mp4 -frames:v 1 -q:v 80 assets/poster/innovation-fest.webp -y"
echo
echo "Next: open index.html in a browser to check, then deploy."
